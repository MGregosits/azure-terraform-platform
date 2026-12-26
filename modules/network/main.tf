locals {
  vnets = {
    hub   = var.hub_cidr
    spoke = var.spoke_cidr
  }

  peerings = {
    hub-to-spoke = { source = "hub", remote = "spoke" }
    spoke-to-hub = { source = "spoke", remote = "hub" }
  }

  cidr_inputs = merge(
    { for key, value in local.vnets : "vnet-${key}" => value },
    { for key, subnet in var.subnets : "subnet-${key}" => subnet.cidr }
  )

  cidr_first = {
    for name, cidr in local.cidr_inputs : name => sum([
      for index, octet in split(".", cidrhost(cidr, 0)) :
      tonumber(octet) * pow(256, 3 - index)
    ])
  }

  cidr_last = {
    for name, cidr in local.cidr_inputs :
    name => local.cidr_first[name] + pow(2, 32 - tonumber(split("/", cidr)[1])) - 1
  }
}

resource "azurerm_virtual_network" "this" {
  for_each = local.vnets

  name                = "vnet-${each.key}"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = [each.value]

  lifecycle {
    precondition {
      condition = (
        local.cidr_last["vnet-hub"] < local.cidr_first["vnet-spoke"] ||
        local.cidr_last["vnet-spoke"] < local.cidr_first["vnet-hub"]
      )
      error_message = "A hub es a spoke CIDR nem fedheti egymast."
    }
  }
}

resource "azurerm_subnet" "this" {
  for_each = var.subnets

  name                 = "snet-${each.key}"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this[each.value.vnet].name
  address_prefixes     = [each.value.cidr]

  private_endpoint_network_policies = each.value.private_endpoint_network_policies

  dynamic "delegation" {
    for_each = each.value.delegation == null ? [] : [each.value.delegation]

    content {
      name = "delegation"

      service_delegation {
        name    = delegation.value
        actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
  }

  lifecycle {
    precondition {
      condition = (
        local.cidr_first["subnet-${each.key}"] >= local.cidr_first["vnet-${each.value.vnet}"] &&
        local.cidr_last["subnet-${each.key}"] <= local.cidr_last["vnet-${each.value.vnet}"]
      )
      error_message = "A ${each.key} subnet CIDR-je nincs a ${each.value.vnet} VNet cimtereben."
    }

    precondition {
      condition = alltrue([
        for other_name, other in var.subnets :
        other_name == each.key || other.vnet != each.value.vnet || (
          local.cidr_last["subnet-${each.key}"] < local.cidr_first["subnet-${other_name}"] ||
          local.cidr_last["subnet-${other_name}"] < local.cidr_first["subnet-${each.key}"]
        )
      ])
      error_message = "A ${each.key} subnet CIDR-je fedi egy masik subnetet ugyanazon a VNeten."
    }
  }
}

resource "azurerm_network_security_group" "this" {
  for_each = var.subnets

  name                = "nsg-${each.key}"
  location            = var.location
  resource_group_name = var.resource_group_name

  dynamic "security_rule" {
    for_each = each.value.nsg_rules

    content {
      name                       = security_rule.value.name
      priority                   = security_rule.value.priority
      direction                  = security_rule.value.direction
      access                     = security_rule.value.access
      protocol                   = security_rule.value.protocol
      source_port_range          = security_rule.value.source_port_range
      destination_port_range     = security_rule.value.destination_port_range
      source_address_prefix      = security_rule.value.source_address_prefix
      destination_address_prefix = security_rule.value.destination_address_prefix
    }
  }
  lifecycle {
    precondition {
      condition = alltrue([
        for rule in each.value.nsg_rules :
        !(
          rule.access == "Allow" &&
          rule.direction == "Inbound" &&
          contains(["*", "0.0.0.0/0", "Internet", "internet"], rule.source_address_prefix) &&
          contains(["*", "22", "3389"], rule.destination_port_range)
        )
      ])
      error_message = "The ${each.key} NSG must not allow SSH or RDP from the internet."
    }
  }
}

resource "azurerm_subnet_network_security_group_association" "this" {
  for_each = var.subnets

  subnet_id                 = azurerm_subnet.this[each.key].id
  network_security_group_id = azurerm_network_security_group.this[each.key].id
}

resource "azurerm_virtual_network_peering" "this" {
  for_each = local.peerings

  name                         = "peer-${each.key}"
  resource_group_name          = var.resource_group_name
  virtual_network_name         = azurerm_virtual_network.this[each.value.source].name
  remote_virtual_network_id    = azurerm_virtual_network.this[each.value.remote].id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}

location                  = "westus2"
hub_cidr                  = "10.2.0.0/16"
spoke_cidr                = "10.3.0.0/16"
key_vault_name            = "kvmgprod2026"
key_vault_admin_object_id = "<ugyanaz az object ID, mint a dev.tfvars-ban>"

subnets = {
  shared = {
    vnet = "hub"
    cidr = "10.2.0.0/24"
    nsg_rules = [
      {
        name                   = "allow-https-from-spoke"
        priority               = 100
        direction              = "Inbound"
        access                 = "Allow"
        protocol               = "Tcp"
        source_address_prefix  = "10.3.0.0/16"
        destination_port_range = "443"
      }
    ]
  }

  apps = {
    vnet       = "spoke"
    cidr       = "10.3.0.0/24"
    delegation = "Microsoft.App/environments"
    nsg_rules = [
      {
        name                       = "allow-lb-probes"
        priority                   = 100
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_address_prefix      = "AzureLoadBalancer"
        destination_address_prefix = "10.3.0.0/24"
        destination_port_range     = "30000-32767"
      },
      {
        name                       = "allow-outbound-mcr"
        priority                   = 110
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_address_prefix      = "10.3.0.0/24"
        destination_address_prefix = "MicrosoftContainerRegistry"
        destination_port_range     = "443"
      },
      {
        name                       = "allow-outbound-afd"
        priority                   = 120
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_address_prefix      = "10.3.0.0/24"
        destination_address_prefix = "AzureFrontDoor.FirstParty"
        destination_port_range     = "443"
      },
      {
        name                       = "allow-outbound-entra"
        priority                   = 130
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_address_prefix      = "10.3.0.0/24"
        destination_address_prefix = "AzureActiveDirectory"
        destination_port_range     = "443"
      },
      {
        name                       = "allow-outbound-monitor"
        priority                   = 140
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_address_prefix      = "10.3.0.0/24"
        destination_address_prefix = "AzureMonitor"
        destination_port_range     = "443"
      }
    ]
  }

  pe = {
    vnet                              = "spoke"
    cidr                              = "10.3.1.0/24"
    private_endpoint_network_policies = "Enabled"
    nsg_rules = [
      {
        name                   = "allow-https-from-hub"
        priority               = 100
        direction              = "Inbound"
        access                 = "Allow"
        protocol               = "Tcp"
        source_address_prefix  = "10.2.0.0/16"
        destination_port_range = "443"
      },
      {
        name                   = "allow-https-from-spoke"
        priority               = 110
        direction              = "Inbound"
        access                 = "Allow"
        protocol               = "Tcp"
        source_address_prefix  = "10.3.0.0/16"
        destination_port_range = "443"
      }
    ]
  }
}

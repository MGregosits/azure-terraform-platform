resource "azurerm_resource_group" "dev" {
  name     = "rg-net-prod"
  location = var.location
}

data "azurerm_client_config" "current" {}

module "network" {
  source = "../../modules/network"

  location            = var.location
  resource_group_name = azurerm_resource_group.dev.name
  hub_cidr            = var.hub_cidr
  spoke_cidr          = var.spoke_cidr
  subnets             = var.subnets
}

module "key_vault" {
  source = "../../modules/key-vault"

  name                = var.key_vault_name
  location            = var.location
  resource_group_name = azurerm_resource_group.dev.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  subnet_id           = module.network.subnet_ids["pe"]
  virtual_network_ids = module.network.vnet_ids
  admin_object_id     = var.key_vault_admin_object_id
}

module "container_app" {
  source = "../../modules/container-app"

  name                     = "prod"
  location                 = var.location
  resource_group_name      = azurerm_resource_group.dev.name
  infrastructure_subnet_id = module.network.subnet_ids["apps"]
  probe_host               = "${var.key_vault_name}.vault.azure.net"
}

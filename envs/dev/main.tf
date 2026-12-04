variable "location" {
  type = string
  default = "westus2"
}

variable "vnet_cidr" {
  type = string
  default = "10.0.0.0/16"
}

resource "azurerm_resource_group" "dev" {
  name = "rg-net-dev"
  location = var.location
}

resource "azurerm_virtual_network" "dev" {
  name = "vnet-dev"
  location = azurerm_resource_group.dev.location
  resource_group_name = azurerm_resource_group.dev.name
  address_space = [var.vnet_cidr]
}

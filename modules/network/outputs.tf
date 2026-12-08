output "vnet_ids" {
  value = { for name, vnet in azurerm_virtual_network.this : name => vnet.id }
}

output "subnet_ids" {
  value = { for name, subnet in azurerm_subnet.this : name => subnet.id }
}

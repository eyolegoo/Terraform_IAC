output "vnet_id" { value = azurerm_virtual_network.this.id }
output "public_subnet_id" { value = azurerm_subnet.public.id }
output "private_subnet_id" { value = azurerm_subnet.mysql.id }
output "public_subnet_cidr" { value = var.public_subnet_cidr }

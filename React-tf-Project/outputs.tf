output "environment" {
  description = "Terraform workspace (environment)"
  value       = terraform.workspace
}

output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}

output "public_ip" {
  description = "Public IP address of the VM"
  value       = azurerm_public_ip.pip.ip_address
}

output "site_url" {
  description = "HTTP URL for the deployed React app"
  value       = "http://${azurerm_public_ip.pip.ip_address}"
}
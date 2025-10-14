variable "resource_group_name" {}
variable "location" {}
variable "name_prefix" {}
variable "server_name" {}
variable "admin_user" {}
variable "admin_password" { sensitive = true }
variable "mysql_version" { default = "8.0" }
variable "sku_name" { default = "Standard_B1ms" }
variable "storage_mb" { default = 32768 }
variable "backup_retention_days" { default = 7 }
variable "db_name" { default = "bookstore" }
variable "vnet_id" {}
variable "delegated_subnet_id" {}
variable "tags" {
  type = map(string)
  default = {}
}

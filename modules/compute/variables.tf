variable "resource_group_name" {}
variable "location" {}
variable "name_prefix" {}
variable "public_subnet_id" {}
variable "vm_size" { default = "Standard_B1s" }
variable "admin_username" { default = "azureuser" }
variable "ssh_public_key" {}

variable "db_name" {}
variable "db_host" {}

variable "db_admin_user" {}
variable "db_admin_password" { sensitive = true }
variable "db_app_user" {}
variable "db_app_password" { sensitive = true }

variable "tags" {
  type    = map(string)
  default = {}
}

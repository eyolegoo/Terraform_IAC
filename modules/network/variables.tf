variable "resource_group_name" {}
variable "location" {}
variable "vnet_name" {}
variable "vnet_cidr" {}
variable "public_subnet_name" {}
variable "public_subnet_cidr" {}
variable "private_subnet_name" {}
variable "private_subnet_cidr" {}
variable "nsg_public_name" {}
variable "nsg_private_name" {}
variable "allowed_ssh_cidr" {}
variable "tags" {
  type    = map(string)
  default = {}
}

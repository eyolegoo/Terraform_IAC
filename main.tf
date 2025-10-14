locals {
  # determine env from workspace
  env = terraform.workspace == "" ? "dev" : terraform.workspace
  name_prefix = "${local.env}-epicbook"

  # read env-specific overrides from var.envs (envs.tfvars)
  env_settings = lookup(var.envs, local.env, {})
  location = lookup(env_settings, "location", "eastus")

  tags = merge({
    project = "epicbook"
    env     = local.env
  }, lookup(env_settings, "tags", {}))
}

resource "azurerm_resource_group" "rg" {
  name     = "${local.name_prefix}-rg"
  location = local.location
  tags     = local.tags
}

module "network" {
  source = "./modules/network"
  resource_group_name = azurerm_resource_group.rg.name
  location = local.location
  vnet_name = "${local.name_prefix}-vnet"
  vnet_cidr = "10.0.0.0/16"
  public_subnet_name = "PublicSubnet-VM"
  public_subnet_cidr = "10.0.1.0/24"
  private_subnet_name = "PrivateSubnet-MySQL"
  private_subnet_cidr = "10.0.2.0/24"
  nsg_public_name = "nsg-public"
  nsg_private_name = "nsg-private"
  allowed_ssh_cidr = lookup(env_settings, "allowed_ssh_cidr", "0.0.0.0/0")
  tags = local.tags
}

module "database" {
  source = "./modules/database"
  resource_group_name = azurerm_resource_group.rg.name
  location = local.location
  name_prefix = local.name_prefix
  server_name = "${local.name_prefix}-mysql"
  admin_user = lookup(env_settings, "db_admin_user", "Godwin")
  admin_password = lookup(env_settings, "db_admin_password", "")
  mysql_version = lookup(env_settings, "mysql_version", "8.0")
  sku_name = lookup(env_settings, "mysql_sku", "Standard_B1ms")
  storage_mb = lookup(env_settings, "mysql_storage_mb", 32768)
  delegated_subnet_id = module.network.private_subnet_id
  vnet_id = module.network.vnet_id
  db_name = lookup(env_settings, "db_name", "bookstore")
  tags = local.tags
}

module "compute" {
  source = "./modules/compute"
  resource_group_name = azurerm_resource_group.rg.name
  location = local.location
  name_prefix = local.name_prefix
  public_subnet_id = module.network.public_subnet_id
  vm_size = lookup(env_settings, "vm_size", "Standard_B1s")
  admin_username = lookup(env_settings, "vm_admin_username", "azureuser")
  ssh_public_key = lookup(env_settings, "ssh_public_key", "")

  db_name = lookup(env_settings, "db_name", "bookstore")
  db_host = module.database.mysql_fqdn

  db_admin_user = lookup(env_settings, "db_admin_user", "Godwin")
  db_admin_password = lookup(env_settings, "db_admin_password", "")
  db_app_user = lookup(env_settings, "db_app_user", "Godwin")
  db_app_password = lookup(env_settings, "db_app_password", "")

  tags = local.tags
}

resource "azurerm_private_dns_zone" "mysql_priv" {
  name                = "privatelink.mysql.database.azure.com"
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "link" {
  name                  = "${var.name_prefix}-mysql-dns-link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.mysql_priv.name
  virtual_network_id    = var.vnet_id
  registration_enabled  = false
}

resource "azurerm_mysql_flexible_server" "mysql" {
  name                = var.server_name
  resource_group_name = var.resource_group_name
  location            = var.location

  administrator_login    = var.admin_user
  administrator_password = var.admin_password

  sku_name  = var.sku_name
  version   = var.mysql_version

  backup_retention_days = var.backup_retention_days

  delegated_subnet_id = var.delegated_subnet_id

  tags = var.tags
}

resource "azurerm_mysql_flexible_database" "db" {
  name                = var.db_name
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mysql_flexible_server.mysql.name
  charset             = "utf8mb4"
  collation           = "utf8mb4_unicode_ci"
}


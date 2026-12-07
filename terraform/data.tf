variable "postgres_admin_password" {
  type      = string
  sensitive = true
}

resource "azurerm_postgresql_flexible_server" "main" {
  name                          = "psql-smartlead"
  zone                          = "1"
  location                      = azurerm_resource_group.main.location
  resource_group_name           = azurerm_resource_group.main.name
  version                       = "15"
  sku_name                      = "B_Standard_B2s"
  storage_mb                    = 32768
  administrator_login           = "smartleadadmin"
  administrator_password        = var.postgres_admin_password
  delegated_subnet_id           = azurerm_subnet.data.id
  private_dns_zone_id           = azurerm_private_dns_zone.postgres_flexible.id
  public_network_access_enabled = false

  depends_on = [azurerm_private_dns_zone_virtual_network_link.postgres_flexible]
}

resource "azurerm_postgresql_flexible_server_database" "smartlead" {
  name      = "smartlead"
  server_id = azurerm_postgresql_flexible_server.main.id
  charset   = "UTF8"
  collation = "en_US.utf8"
}
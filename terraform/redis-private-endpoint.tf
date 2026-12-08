# Day 13 addendum (closes Day 12 issues log #11): bring Redis inside
# the Day 9 architecture. redis-smartlead was created by CLI (see
# cache.tf) and stays CLI-managed; its private endpoint and DNS are
# Terraform-managed here, the same split the stack already documents.
# Subresource and DNS zone verified against Microsoft Learn's Azure
# services DNS zone configuration table (Microsoft.Cache/
# redisEnterprise, subresource redisEnterprise, zone
# privatelink.redis.azure.net). The app keeps connecting to
# redis-smartlead.eastus2.redis.azure.net:10000; inside the VNet the
# name now resolves to the endpoint's private address.

locals {
  redis_cluster_id = "/subscriptions/${data.azurerm_client_config.current.subscription_id}/resourceGroups/${azurerm_resource_group.main.name}/providers/Microsoft.Cache/redisEnterprise/redis-smartlead"
}

resource "azurerm_private_endpoint" "redis" {
  name                = "pe-redis-smartlead"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  subnet_id           = azurerm_subnet.endpoints.id

  private_service_connection {
    name                           = "psc-redis-smartlead"
    private_connection_resource_id = local.redis_cluster_id
    subresource_names              = ["redisEnterprise"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "redis-dns"
    private_dns_zone_ids = [azurerm_private_dns_zone.redis.id]
  }
}

resource "azurerm_private_dns_zone" "redis" {
  name                = "privatelink.redis.azure.net"
  resource_group_name = azurerm_resource_group.main.name
}

resource "azurerm_private_dns_zone_virtual_network_link" "redis" {
  name                  = "link-vnet-smartlead-redis"
  resource_group_name   = azurerm_resource_group.main.name
  private_dns_zone_name = azurerm_private_dns_zone.redis.name
  virtual_network_id    = azurerm_virtual_network.main.id
  registration_enabled  = false
}

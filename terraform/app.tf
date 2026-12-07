/* app.tf — create this file in cloud-engineer-30, at
week2/smartlead-on-azure/terraform/, beside backend.tf and
network.tf. NOT in _crewsite-smartlead: that repo holds the app
code and the Dockerfile only. All Terraform lives here.
*/


resource "azurerm_container_app_environment" "main" {
  name                     = "cae-smartlead"
  location                 = azurerm_resource_group.main.location
  resource_group_name      = azurerm_resource_group.main.name
  infrastructure_subnet_id = azurerm_subnet.infra.id
  # Azure assigns the environment an infrastructure resource group
  # (ME_cae-smartlead_rg-smartlead_eastus2) at creation. The provider
  # treats that API-set value as ForceNew drift against a config that
  # never chose it, so every plan wanted to replace the environment
  # (and, by cascade, the app). Ignoring it keeps the plan honest
  # without recreating a working deployment. Remove this block if
  # the infrastructure resource group ever needs to change.
  lifecycle {
    ignore_changes = [infrastructure_resource_group_name]
  }
}
resource "azurerm_container_app" "smartlead" {
  name                         = "ca-smartlead"
  container_app_environment_id = azurerm_container_app_environment.main.id
  resource_group_name          = azurerm_resource_group.main.name
  revision_mode                = "Single"
  workload_profile_name        = "Consumption"
  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.smartlead.id]
  }

  registry {
    server   = "acrdereksmartlead.azurecr.io"
    identity = azurerm_user_assigned_identity.smartlead.id
  }
  # Day 11: the one system secret (n8n webhook header secret) is pulled
  # from Key Vault by the app's user-assigned identity at revision start.
  # Versionless secret ID: rotations in the vault need no Terraform change.
  # The value itself was placed with the CLI and never enters state.
  secret {
    name                = "webhook-secret"
    key_vault_secret_id = "https://kv-derek-smartlead.vault.azure.net/secrets/n8n-webhook-secret"
    identity            = azurerm_user_assigned_identity.smartlead.id
  }

  # Day 12: the database connection string, same pattern as Day 11.
  secret {
    name                = "database-url"
    key_vault_secret_id = "https://kv-derek-smartlead.vault.azure.net/secrets/database-url"
    identity            = azurerm_user_assigned_identity.smartlead.id
  }

  # Day 12 Step 5: the Redis connection string, same pattern again.
  secret {
    name                = "redis-url"
    key_vault_secret_id = "https://kv-derek-smartlead.vault.azure.net/secrets/redis-url"
    identity            = azurerm_user_assigned_identity.smartlead.id
  }
  template {
    min_replicas = 1
    max_replicas = 3 # revisited on Day 13 after load data
    container {
      name   = "smartlead"
      image  = "acrdereksmartlead.azurecr.io/smartlead:latest"
      cpu    = 0.5
      memory = "1Gi"
      env {
        name        = "WEBHOOK_SECRET"
        secret_name = "webhook-secret"
      }
      env {
        name        = "DATABASE_URL"
        secret_name = "database-url"
      }
      env {
        name        = "REDIS_URL"
        secret_name = "redis-url"
      }
    }
  }
  ingress {
    external_enabled = true
    target_port      = 8000
    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }
}

data "azurerm_container_registry" "main" {
  name                = "acrdereksmartlead"
  resource_group_name = azurerm_resource_group.main.name
}

resource "azurerm_role_assignment" "acr_pull" {
  scope                = data.azurerm_container_registry.main.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_user_assigned_identity.smartlead.principal_id
}

resource "azurerm_user_assigned_identity" "smartlead" {
  name                = "id-smartlead"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
}


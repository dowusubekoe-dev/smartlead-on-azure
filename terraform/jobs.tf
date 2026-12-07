# Day 12: one-off migration runner. Container Apps exec into the app
# replica failed repeatedly (ClusterExecFailure), so migrations run as
# a manual job in the same environment, with the same identity and
# secret as the app. The job's command is the migration; a failed
# migration fails the job execution.
resource "azurerm_container_app_job" "migrate" {
  name                         = "job-smartlead-migrate"
  location                     = azurerm_resource_group.main.location
  resource_group_name          = azurerm_resource_group.main.name
  container_app_environment_id = azurerm_container_app_environment.main.id
  replica_timeout_in_seconds   = 300
  replica_retry_limit          = 0

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.smartlead.id]
  }

  registry {
    server   = "acrdereksmartlead.azurecr.io"
    identity = azurerm_user_assigned_identity.smartlead.id
  }

  secret {
    name                = "database-url"
    key_vault_secret_id = "https://kv-derek-smartlead.vault.azure.net/secrets/database-url"
    identity            = azurerm_user_assigned_identity.smartlead.id
  }

  manual_trigger_config {
    parallelism              = 1
    replica_completion_count = 1
  }

  template {
    container {
      name    = "migrate"
      image   = "acrdereksmartlead.azurecr.io/smartlead:latest"
      cpu     = 0.5
      memory  = "1Gi"
      command = ["/bin/sh", "-c", "alembic upgrade head && alembic current"]

      env {
        name        = "DATABASE_URL"
        secret_name = "database-url"
      }
    }
  }

  # The provider records workload_profile_name = "Consumption" at
  # creation, but the API reads it back as null on this
  # Consumption-only environment, so every plan wants to remove it.
  # Same provider quirk class as the Day 10 environment fix: ignore it.
  lifecycle {
    ignore_changes = [workload_profile_name]
  }
}
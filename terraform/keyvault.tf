# Day 11 — Key Vault for SmartLead secrets.
# Source: week2 guide Day 11 block (via day11-prep/keyvault.tf), with two
# adaptations made on the day and recorded in the Day 11 notes:
# 1. The guide block referenced azurerm_container_app.smartlead.identity[0].principal_id,
#    but the app carries NO system-assigned identity (Day 10: UserAssigned only).
#    The identity that holds AcrPull is the user-assigned identity, so the
#    Secrets User grant targets azurerm_user_assigned_identity.smartlead,
#    mirroring the existing acr_pull assignment in app.tf.
# 2. An operator grant (Key Vault Secrets Officer for the signed-in user) is
#    added: under RBAC authorization the vault creator gets no data-plane
#    rights automatically, and the secrets are set with the CLI after apply.

data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "main" {
  name                      = "kv-derek-smartlead"
  location                  = azurerm_resource_group.main.location
  resource_group_name       = azurerm_resource_group.main.name
  tenant_id                 = data.azurerm_client_config.current.tenant_id
  sku_name                  = "standard"
  enable_rbac_authorization = true
  purge_protection_enabled  = false # lab only; a production vault keeps purge protection on
}

# The container app's identity gets Secrets User (read only, nothing more)
resource "azurerm_role_assignment" "app_kv" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.smartlead.principal_id
}

# The operator (Derek, signed in) gets Secrets Officer to place the secrets
resource "azurerm_role_assignment" "operator_kv" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

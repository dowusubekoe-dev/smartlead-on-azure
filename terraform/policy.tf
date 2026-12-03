# Day 11 — one Azure Policy guardrail on rg-smartlead, shown evaluating.
# Built-in definition picked live on the day with `az policy definition list`:
# "Network interfaces should not have public IPs" (fixed Deny effect, no
# parameters), definition 83a86a26-fd1f-447c-b59d-e51f44264114. This is the
# real policy behind the guide's "deny public IP" example; the guide's
# placeholder definition ID was replaced with this verified one.

resource "azurerm_resource_group_policy_assignment" "no_public_ip_nic" {
  name                 = "deny-public-ip-on-nic"
  display_name         = "Deny public IPs on network interfaces (rg-smartlead)"
  description          = "Day 11 guardrail: no network interface in rg-smartlead may be created with a public IP address."
  resource_group_id    = azurerm_resource_group.main.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/83a86a26-fd1f-447c-b59d-e51f44264114"
  enforce              = true
}

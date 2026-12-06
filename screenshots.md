# Day 8 screenshots - Azure portal evidence

Captured 2026-11-27 in my Chrome during the Day 8 session,
landscape, 1560 x 724 px. The browser tooling could not export the
PNGs directly; the files were recovered from the browser session's
own snapshot frames and saved here as PNGs. The subscription ID,
the tenant ID, and the signed-in account block in the portal header
are blurred in these committed copies (public repo); the names,
statuses, and figures that carry the evidence stay readable.

1. 01-subscription.png - Azure Subscription 1 overview showing
   Status: Active, Offer Pay-As-You-Go, my role Owner.
2. 02-resource-group.png - rg-smartlead overview showing Location:
   East US 2 and the resources list containing the storage account
   stderektfstate (Storage account, East US 2).
3. 03-storage-account.png - stderektfstate Overview: Location
   eastus2, Performance Standard, Replication Locally redundant
   storage (LRS), Account kind StorageV2, Provisioning state
   Succeeded, created 11/27/2026 5:29 AM; the Security section shows
   Minimum TLS version 1.2.
4. 04-tfstate-container.png - inside the tfstate container: the blob
   smartlead.tfstate, Block blob, 180 B, Available, last modified
   11/27/2026 6:12 AM. Remote state is real, not just configured.
5. 05-budget.png - Budgets at the Azure Subscription 1 scope:
   monthly-guard, Monthly, $10.00, Evaluated spend $0.00; a second
   budget, azure_user ($10.00, Annually), is in the same list.
6. Terminal evidence - terraform init and the empty plan are saved
   as text instead of a PNG, the Week 1 Day 6 precedent for
   terminal-driven days: terraform/plan-day8.log holds the plan
   output from a fresh-shell re-run after my own run, "No changes.
   Your infrastructure matches the configuration." Init is proven by
   the state blob in item 4 and the azurerm provider present under
   terraform/.terraform.

# Day 9 screenshots - Azure portal evidence

Captured 2026-11-30 in my Chrome during the Day 9 session. The
browser tooling could not export the PNGs directly; the files were
recovered from the browser session's own snapshot frames and saved
here as PNGs. The subscription ID and the signed-in account block
in the portal header are masked in these committed copies (public
repo); the names, statuses, and figures that carry the evidence
stay readable.

1. day9-00-resource-group.png - rg-smartlead overview after the
   core apply: the Private DNS zone, the tfstate storage account,
   and vnet-smartlead (the two NSGs were added minutes later).
2. day9-01-vnet-overview.png - vnet-smartlead Overview: Address
   space 10.30.0.0/16, Location East US 2, Subnets: 2 subnets.
3. day9-02-subnets.png - Subnets list after the NSG apply:
   snet-infra 10.30.0.0/23, 507 available IPs, delegated to
   Microsoft.App/environments, security group nsg-infra;
   snet-endpoints 10.30.4.0/24, 251 available IPs, no delegation,
   security group nsg-endpoints.
4. day9-03-nsg-endpoints.png - nsg-endpoints Inbound security
   rules: the one custom rule, deny-internet-inbound (priority
   100, source Internet, Deny), above the default rules
   (AllowVnetInBound 65000, AllowAzureLoadBalancerInBound 65001,
   DenyAllInBound 65500).
5. day9-04-dns-zone-link.png - Private DNS zone
   privatelink.postgres.database.azure.com, Virtual Network Links:
   link-vnet-smartlead, Link Status Completed, Virtual Network
   vnet-smartlead, Auto-Registration Disabled.
6. Terminal evidence - terraform plan after apply is saved as
   text instead of a PNG, the Day 8 precedent:
   terraform/plan-day9.log holds the post-apply plan output,
   "No changes. Your infrastructure matches the configuration."

# Day 10 screenshots - Azure portal evidence

Captured 2026-12-01 in my Chrome during the Day 10 close-out,
landscape, 1656 x 1080 px. As on Day 8, the files were recovered
from the browser session's own snapshot frames and saved here as
PNGs. The subscription ID and the signed-in account block in the
portal header are masked in these committed copies (public
repo); the names, statuses, and figures that carry the evidence
stay readable.

1. day10-00-container-app.png - Container App ca-smartlead,
   Overview: Status Running, Application Url
   ca-smartlead.gentlesky-1de2e824.eastus2.azurecontainerapps.io,
   Container Apps Environment cae-smartlead, Location East US 2,
   Environment type Workload profiles.
2. day10-01-revisions.png - ca-smartlead, Revisions and
   replicas: the one revision ca-smartlead--72w3tb3, created
   12/1/2026 7:09:38 AM, Running status, Traffic 100,
   Replicas 1.
3. day10-02-acr-repository.png - Container registry
   acrdereksmartlead, Repositories: repository smartlead,
   Tag count 1, Manifest count 1, tag latest, last modified
   12/1/2026 5:45 AM EST.
4. day10-03-environment.png - Container Apps Environment
   cae-smartlead, Overview: Status Succeeded, Virtual network
   vnet-smartlead, Infrastructure subnet snet-infra, Static IP
   20.96.70.96, Applications 1 (ca-smartlead).
5. Terminal evidence - terraform plan after apply is saved as
   text instead of a PNG, the Day 8/9 precedent:
   terraform/plan-day10.log holds the post-apply plan output,
   "No changes. Your infrastructure matches the configuration."
   The full az containerapp show output is saved beside it as
   terraform/day10-containerapp-show.json.

## Day 11 (2026-12-03) — identity and secrets

1. day11-04-keyvault-overview.png — Key Vault overview (portal),
   captured 2026-12-06 in Derek's Chrome: kv-derek-smartlead in
   rg-smartlead, East US 2, Standard, Vault URI
   https://kv-derek-smartlead.vault.azure.net/, soft-delete Enabled,
   purge protection Disabled. CLI equivalent also filed as
   terraform/day11-keyvault-show.json.
2. day11-05-keyvault-iam.png — Key Vault Access control (IAM), role
   assignments (portal), captured 2026-12-06: Key Vault Secrets User
   for id-smartlead (managed identity, this resource), Key Vault
   Secrets Officer for the operator (this resource), Owner inherited
   from the subscription.
3. day11-06-container-app-secrets.png — Container app Secrets page
   (portal, under Security in this portal version), captured
   2026-12-06: webhook-secret and database-url listed, values masked.
   Corroborated by day11-07-container-app-env-vars.png: WEBHOOK_SECRET
   and DATABASE_URL both "Reference a secret" on revision
   ca-smartlead--0000002. CLI equivalent filed as
   terraform/day11-containerapp-show.json.
4. day11-03-terminal-grep.png — the repo grep for password/secret in both
   repos, rendered from the real output: identifiers and config only, no
   secret values.
5. day11-08-policy-assignment.png — Azure Policy assignment detail
   (portal), captured 2026-12-06: deny-public-ip-on-nic on rg-smartlead,
   assigned by dowusubekoe@outlook.com, enforcement Default.
   Corroborated by day11-09-policy-definition.png: the built-in policy
   "Network interfaces should not have public IPs" (83a86a26, v1.0.0)
   with available effect Deny; the compliance page showed the
   assignment Compliant (0 of 0 non-compliant). CLI equivalent filed
   as terraform/day11-policy-assignment.json. Compliance rows: none,
   because the group holds zero network interfaces for the policy to
   evaluate (verified by CLI).

# Secrets handling — SmartLead (Day 11, 2026-12-03)

The rule: no secret value lives in code, in either git repo, or in plain
environment configuration. Secret values live in Azure Key Vault
`kv-derek-smartlead` (rg-smartlead, Standard SKU, RBAC authorization on).

## What is in the vault

| Secret name | What it is | Who consumes it |
|---|---|---|
| `n8n-webhook-secret` | The X-Webhook-Secret header value the n8n lead-intake workflow sends (added 2026-11-29) | Exposed to ca-smartlead as env `WEBHOOK_SECRET` via a Key Vault reference; n8n holds its own copy in its credential store |

That is the complete inventory as of Day 11. The app reads one other
environment value, `DATABASE_URL`, which is unset in Azure (SQLite
default in the container) and is not a secret today. Database and Redis
credentials arrive on Day 12 and go straight into this vault.

## Who can read what

- `id-smartlead` (the container app's user-assigned identity):
  **Key Vault Secrets User** on this vault. Read only. It can fetch
  secret values at runtime and nothing else: no secret writes, no key
  or certificate access, no vault management. The same identity holds
  AcrPull on acrdereksmartlead for image pulls.
- Derek's signed-in operator account: **Key Vault Secrets Officer** on
  this vault, so secrets can be placed and rotated with the CLI. Under
  RBAC authorization the vault creator receives no data-plane rights
  automatically; this grant is deliberate and scoped to this vault.
- Nobody else has any role on the vault.

## How the app receives the secret

Terraform (`terraform/app.tf`) declares a Container Apps secret named
`webhook-secret` with the versionless Key Vault secret ID and the
user-assigned identity; the container's `WEBHOOK_SECRET` env var binds
to it with `secretRef`. The platform fetches the value with the identity
at revision start. Rotating the value in the vault needs no Terraform
change (versionless ID); a revision restart picks the new value up.
Known gap, recorded honestly: the app code does not yet validate the
header against `WEBHOOK_SECRET`; that is an app change for a later day.

## Evidence

- `git grep -i "password\|secret" -- ':!*.md'` in smartlead-on-azure:
  9 matches, all identifiers/config (the secret block, the vault URL,
  an empty `passwordSecretRef` in the Day 10 JSON). In
  _crewsite-smartlead: 1 match, a .gitignore comment. No values anywhere.
- The webhook secret value exists on disk in exactly one file, the
  operator record `_projects/_n8n/webhook-secret.txt` (not in any repo).
  The vault is now the system of record; deleting that file is Derek's
  call, left open on purpose at Day 11 close.

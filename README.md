# SmartLead on Azure

I am deploying SmartLead, my lead capture and follow-up app, to Azure
Container Apps with Terraform. This repo is the deployment: the
Terraform, the pipeline, and the evidence. The application code lives
in its own repo (crewsite-smartlead, private). This deployment is
Week 2 of my Cloud Engineer 30-day program; the day-by-day journal
for the program, including this week, is in
[cloud-engineer-30-day-program](https://github.com/dowusubekoe-dev/cloud-engineer-30-day-program).

SmartLead's real data stays local. Azure gets seed and test data only.

## Where the week stands

- **Day 8 (complete 2026-11-27, except my drill recording):**
  Terraform on Azure with remote state. The azurerm backend is live
  in Azure Storage (resource group rg-smartlead, eastus2,
  Standard_LRS, TLS 1.2 minimum), `terraform init` succeeds against
  it, and `terraform plan` is verified empty. A $10/mo budget guard
  was verified on the subscription before anything was built. The
  day's notes and the portal capture record are in notes.md and
  screenshots.md.
- **Day 9 (planned):** the network in Terraform first: VNet, the
  delegated Container Apps subnet, an endpoints subnet, NSGs, and the
  Private DNS groundwork for PostgreSQL.
- **Day 10 (planned):** SmartLead running on Container Apps, image in
  Azure Container Registry, pulled by managed identity.
- **Day 11 (planned):** secrets in Key Vault, read by the app's
  managed identity, plus one Azure Policy assignment shown evaluating.
- **Day 12 (planned):** PostgreSQL Flexible Server and Redis replace
  the local SQLite data layer, with deliberate connection pool
  settings and a cache-aside read path.
- **Day 13 (planned):** GitHub Actions deployment with OIDC
  federated login (no stored Azure password) and HTTP scale rules.
- **Day 14 (planned):** load test with Locust, one measured fix, and
  Scaling Write-Up v1: what broke, what I changed, what the numbers
  did.

## Layout

- `terraform/` — the azurerm code, starting with `backend.tf`
  (remote state in Azure Storage, key `smartlead.tfstate`).
- `notes.md` — my working notes per day, facts as verified live.
- `screenshots.md` — the console evidence list per day; captures land
  in `screenshots/`.
- `drill-script-day8.md` — the Day 8 spoken drill, word for word.

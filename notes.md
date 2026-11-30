# Day 8 notes - Azure refresh + Terraform on Azure

Filled in after the run, 2026-11-27. Facts only as verified live.

- Subscription confirmed (name / id): Azure Subscription 1, id starts
  c6172d8a. My az default had been pointing at a different
  subscription; Step 0 of the Week 2 README set the right one.
- monthly-guard budget confirmed in Cost Management: yes. $10/mo Cost
  budget on this subscription, verified by API before the build and
  seen in the portal during the run. A second $10 budget named
  azure_user also exists on the subscription.
- rg-smartlead created or already existed: created by me this
  session, in eastus2.
- Storage account name used (stderektfstate or replacement):
  stderektfstate, as planned. Standard_LRS, TLS 1.2 minimum,
  StorageV2.
- tfstate container created: yes. Creating it printed a warning that
  no credentials were provided and the CLI would query for the
  account key; the create still returned {"created": true}. The
  cleaner pattern is --auth-mode login with RBAC instead of the
  account key; noted for later, not needed today.
- terraform init result (backend line as printed): succeeded on the
  azurerm backend, on the second attempt (see the difference note
  below). The state blob smartlead.tfstate exists in the tfstate
  container.
- terraform plan result (empty plan, or the finding): empty plan.
  "No changes. Your infrastructure matches the configuration." Muse
  re-ran plan from a fresh shell after the run and got the same
  result; that output is saved as terraform/plan-day8.log.
- Anything that differed from the session plan, and why: my first
  terraform init failed with SubscriptionNotFound even though every
  az command was correct and the resource group and storage were in
  the right subscription. Cause: cohort-era ARM_* variables exported
  in my .bashrc (a service principal's client ID and secret, plus
  subscription and tenant IDs for a cohort subscription). The azurerm
  provider reads those variables before it ever looks at the az CLI
  login. Fix: unset the four variables in the open terminal, and the
  whole ARM_* block in .bashrc is now commented out with a backup
  kept, so Terraform authenticates through my az CLI login. The
  Week 2 README preflight and Step 0 now carry this finding.
- Cost left standing after Day 8 (expected: tfstate storage only):
  the tfstate storage account only, pennies. Nothing else was
  created and left running.
- Still missing / carries to Day 9: the drill recording (script
  ready in drill-script-day8.md; recording is mine to make). The
  portal screenshots were captured during the run; see
  screenshots.md for the capture record. Day 9 opens with the
  network build and the internal vs external Container Apps
  environment decision.

## Day 9 - Network first (2026-11-30)

- Resource-group handling: IMPORT. rg-smartlead was created with
  the az CLI on Day 8; Day 9 opened by adding the
  azurerm_resource_group.main block and importing the group, so
  Terraform manages it and no plan tries to recreate it.
- Applied from terraform/network.tf: vnet-smartlead
  (10.30.0.0/16, East US 2); snet-infra 10.30.0.0/23 delegated to
  Microsoft.App/environments; snet-endpoints 10.30.4.0/24. The
  10.30 design was settled on 2026-11-29; the filed 10.0.0.0/16
  four-/24 design cannot host a Container Apps environment (the
  delegated subnet needs /23 or larger).
- NSGs: nsg-infra (no custom rules; Microsoft guidance is not to
  restrict the delegated Container Apps subnet, Azure defaults
  govern) and nsg-endpoints with one custom inbound rule,
  deny-internet-inbound (priority 100, source Internet, Deny).
  Both associated to their subnets; verified in the portal and
  by az CLI.
- Private DNS zone privatelink.postgres.database.azure.com
  created and linked to the VNet (link-vnet-smartlead, Completed,
  auto-registration disabled). The private endpoint itself is
  Day 12; the DNS records arrive with it.
- Verified after apply: terraform plan returns "No changes. Your
  infrastructure matches the configuration." Saved as
  terraform/plan-day9.log. Screenshots: see screenshots.md,
  Day 9 section. Cost: VNet, NSGs, and the DNS zone are
  effectively free; nothing paid appeared in any plan.
- Guide gaps found and patched the same day in both copies of
  week2-README.md: the Day 9 section still carried the stale
  "reconcile before building" CIDR warning after the 2026-11-29
  decision, and its sketch wrote the service_delegation block as
  a one-liner with two arguments, which is invalid HCL. Both are
  fixed.
- Still open after Day 9: the internal vs external Container Apps
  environment decision and its trade-off note for the repo README
  (Day 9 task in the guide, not yet decided); the repo
  architecture diagram still shows the superseded 10.0 design and
  needs its redraw to 10.30; the Day 9 drill recording (script
  ready in the Day 9 prep package; recording is mine to make).

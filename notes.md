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

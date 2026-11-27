# Day 8 screenshots - Azure refresh + Terraform on Azure

Landscape orientation, viewport 1600 px wide or more, PNG viewport
captures (standing rule, 2026-11-21). Save into the Day 8 folder's
screenshots/ subfolder in the WSL course repo.

1. Subscription proof: `az account show` output or the portal
   subscription page showing "Azure Subscription 1" as the active
   subscription for the session.
2. Resource group: rg-smartlead in eastus2, status and region
   visible.
3. State storage: the stderektfstate storage account overview
   (Standard_LRS, TLS 1.2 minimum) and the tfstate container inside
   it.
4. Billing guard: the monthly-guard budget in Cost Management with
   its alert setting, confirming the guard was on before the build.
5. Test result: terminal capture of `terraform init` completing on
   the azurerm backend and `terraform plan` returning an empty plan.
   This is the day's Prove-it shot; if either command failed, the
   screenshot is the error as it appeared, not a retake after a fix.

# Day 8 screenshots - Azure portal evidence

Capture record, 2026-11-27. The five portal pages below were opened
read-only in my Chrome and captured between 06:12 and 06:18 EST;
Muse verified each page's contents from the capture session. The
browser tooling cannot export the PNG files themselves (the same
limit hit on Week 1 Day 5), so the files are still to be dropped
into screenshots/ under the names below; this record is the evidence
until they are. Captures are landscape, 1560 x 724 px.

1. Subscription proof - file 01-subscription.png (pending drop-in).
   Azure Subscription 1 overview showing Status: Active, Offer
   Pay-As-You-Go. (The subscription ID is visible on the portal page
   itself; it stays out of these notes on purpose.)
2. Resource group rg-smartlead - file 02-resource-group.png
   (pending drop-in). Overview showing Location: East US 2,
   Subscription: Azure Subscription 1, and the resources list
   containing the storage account stderektfstate (East US 2).
3. State storage - files 03-storage-account.png and
   04-tfstate-container.png (pending drop-in). stderektfstate
   Overview: Location eastus2, Performance Standard, Replication
   Locally redundant storage (LRS), Account kind StorageV2,
   Provisioning state Succeeded, created 11/27/2026 5:29 AM. The
   tfstate container's file list shows the blob smartlead.tfstate,
   Block blob, 180 B, Available: remote state is real, not just
   configured.
4. Budget guard - file 05-budget.png (pending drop-in). Budgets at
   the Azure Subscription 1 scope showing monthly-guard: Monthly
   reset, Budget $10.00, Evaluated spend $0.00. A second budget,
   azure_user ($10.00, Annually), is visible in the same list.
5. Terminal evidence - terraform init and the empty plan. Saved as
   text instead of a PNG, the Week 1 Day 6 precedent for
   terminal-driven days: terraform/plan-day8.log holds the plan
   output from a fresh-shell re-run after my own run, "No changes.
   Your infrastructure matches the configuration." Init is proven by
   the state blob in item 3 and the azurerm provider present under
   terraform/.terraform. My own terminal capture can replace this if
   I want the PNG as well.

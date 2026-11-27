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

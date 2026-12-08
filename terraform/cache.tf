# Azure Managed Redis (redis-smartlead) is created by CLI, not Terraform:
# Azure Cache for Redis is retired for new instances, and the
# azurerm_managed_redis resource only exists in azurerm provider v4
# (this stack is on 3.x). Command used, 2026-12-04:
#   az managedredis create -n redis-smartlead -g rg-smartlead -l eastus2 --sku Balanced_B0
# Import into Terraform belongs with the provider v4 upgrade.
# Day 13 addendum (2026-12-08): the cluster's private endpoint and
# its private DNS zone are Terraform-managed in
# redis-private-endpoint.tf, and the cluster's public network access
# is Disabled. The app reaches Redis only inside the VNet.
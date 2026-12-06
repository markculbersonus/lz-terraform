terraform {
  backend "azurerm" {
    resource_group_name  = "rg-mc-tfstate-lab-eus2"
    storage_account_name = "stmctfstatez4k2ot"
    container_name       = "tfstate"
    key                  = "bootstrap.tfstate" # the notebook's file name inside the drawer
    use_azuread_auth     = true                # use your Entra badge, not keys (we threw them away 🔑🗑️)
  }
}
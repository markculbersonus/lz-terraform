terraform {
  backend "azurerm" {
    resource_group_name  = "rg-mc-tfstate-lab-eus2"
    storage_account_name = "stmctfstatez4k2ot"
    container_name       = "tfstate"
    key                  = "lab.tfstate" # 📓 a NEW notebook, same drawer
    use_azuread_auth     = true
  }
}
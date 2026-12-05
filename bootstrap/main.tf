# Values used in more than one place, written once
locals {
  location = "eastus2"

  # Every resource gets these labels (SOP rule: tag everything)
  tags = {
    owner       = "mark"
    environment = "lab"
    project     = "lz-terraform"
    cost-center = "portfolio"
  }
}

# The shelf that holds the state storage
resource "azurerm_resource_group" "tfstate" {
  name     = "rg-mc-tfstate-lab-eus2"
  location = local.location
  tags     = local.tags
}
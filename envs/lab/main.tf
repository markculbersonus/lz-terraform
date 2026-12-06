locals {
  location = "eastus2"
  tags = {
    owner       = "mark"
    environment = "lab"
    project     = "lz-terraform"
    cost-center = "portfolio"
  }
}

# 🌱 First resource built by the pipeline: the hub's resource group
resource "azurerm_resource_group" "hub" {
  name     = "rg-mc-hub-lab-eus2"
  location = local.location
  tags     = local.tags
}
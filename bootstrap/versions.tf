terraform {
  # Which Terraform CLI versions may run this code
  required_version = ">= 1.9"

  # Which providers (plugins) to download, and from where
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm" # Azure resources
      version = "~> 4.0"            # any 4.x, never 5.0
    }
    azuread = {
      source  = "hashicorp/azuread" # Entra ID objects
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"  # makes the storage name unique
      version = "~> 3.6"
    }
  }
}

provider "azurerm" {
  features {}

  # The storage account will have access keys turned OFF,
  # so Terraform must use your Entra login to manage containers.
  storage_use_azuread = true
}
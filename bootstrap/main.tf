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

# 6 random characters so the storage name is globally unique
resource "random_string" "suffix" {
  length  = 6
  upper   = false # storage names must be lowercase
  special = false # no symbols allowed
}

resource "azurerm_storage_account" "tfstate" {
  name                = "stmctfstate${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.tfstate.name
  location            = azurerm_resource_group.tfstate.location

  account_tier             = "Standard"
  account_replication_type = "LRS" # 3 copies in one datacenter (cheap, fine for a lab)

  # --- Safety features ---
  shared_access_key_enabled       = false    # 🔑 no master keys, Entra login only
  default_to_oauth_authentication = true     # portal uses your login too
  min_tls_version                 = "TLS1_2" # 🔒 modern encryption in transit
  https_traffic_only_enabled      = true     # no plain http
  allow_nested_items_to_be_public = false    # nothing inside can be made public

  blob_properties {
    versioning_enabled = true # 🕰️ keeps every old copy of the state

    delete_retention_policy {
      days = 30 # ♻️ deleted blob? undo for 30 days
    }

    container_delete_retention_policy {
      days = 30 # ♻️ deleted the whole drawer? undo too
    }
  }

  tags = local.tags
}

resource "azurerm_storage_container" "tfstate" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.tfstate.id
  container_access_type = "private"
}

# Who am I right now? (whoever ran az login)
data "azurerm_client_config" "current" {}

# Give ME a badge to read/write the state inside the box
resource "azurerm_role_assignment" "me_state" {
  scope                = azurerm_storage_account.tfstate.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}
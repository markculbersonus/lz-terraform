locals {
  github_repo   = "markculbersonus@329317875/lz-terraform@1482855770"
  github_issuer = "https://token.actions.githubusercontent.com" # GitHub's wristband booth
  aad_audience  = ["api://AzureADTokenExchange"]                # "this wristband is for Azure"
}

# ---------- Robot 1: PLAN (look, don't touch) ----------
resource "azurerm_user_assigned_identity" "tf_plan" {
  name                = "id-mc-tf-plan"
  resource_group_name = azurerm_resource_group.tfstate.name
  location            = azurerm_resource_group.tfstate.location
  tags                = local.tags
}

# Badge rule: GitHub may become this robot on pull requests
resource "azurerm_federated_identity_credential" "tf_plan_pr" {
  name                      = "github-pull-request"
  user_assigned_identity_id = azurerm_user_assigned_identity.tf_plan.id
  issuer                    = local.github_issuer
  audience                  = local.aad_audience
  subject                   = "repo:${local.github_repo}:pull_request"
}

# Badge rule: ...and on the main branch (nightly drift check, reports)
resource "azurerm_federated_identity_credential" "tf_plan_main" {
  name                      = "github-main"
  user_assigned_identity_id = azurerm_user_assigned_identity.tf_plan.id
  issuer                    = local.github_issuer
  audience                  = local.aad_audience
  subject                   = "repo:${local.github_repo}:ref:refs/heads/main"
}

# ---------- Robot 2: APPLY (build things) ----------
resource "azurerm_user_assigned_identity" "tf_apply" {
  name                = "id-mc-tf-apply"
  resource_group_name = azurerm_resource_group.tfstate.name
  location            = azurerm_resource_group.tfstate.location
  tags                = local.tags
}

# Badge rule: ONLY when the job runs in the approval-gated "lab" environment
resource "azurerm_federated_identity_credential" "tf_apply_lab" {
  name                      = "github-env-lab"
  user_assigned_identity_id = azurerm_user_assigned_identity.tf_apply.id
  issuer                    = local.github_issuer
  audience                  = local.aad_audience
  subject                   = "repo:${local.github_repo}:environment:lab"
}
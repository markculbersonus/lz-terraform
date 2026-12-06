# Look up the subscription we're in (for its ID / scope)
data "azurerm_subscription" "current" {}

# ========== 🤖👀 PLAN robot: look at everything, lock the notebook ==========

# Can SEE every resource in the subscription, but change nothing
resource "azurerm_role_assignment" "plan_reader" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Reader"
  principal_id         = azurerm_user_assigned_identity.tf_plan.principal_id
  principal_type       = "ServicePrincipal"
}

# Can hang the 🔒 "IN USE" sign (blob lease) on the state file, only in the tfstate drawer
resource "azurerm_role_assignment" "plan_state" {
  scope                = azurerm_storage_container.tfstate.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.tf_plan.principal_id
  principal_type       = "ServicePrincipal"
}

# ========== 🤖🔨 APPLY robot: build things, update the notebook ==========

# Can CREATE / CHANGE / DELETE resources (but NOT give out permissions)
resource "azurerm_role_assignment" "apply_contributor" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.tf_apply.principal_id
  principal_type       = "ServicePrincipal"
}

# Can GIVE OUT permissions (needed because Terraform will create role assignments)
resource "azurerm_role_assignment" "apply_rbac_admin" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Role Based Access Control Administrator"
  principal_id         = azurerm_user_assigned_identity.tf_apply.principal_id
  principal_type       = "ServicePrincipal"
}

# Can read/write the notebook, only in the tfstate drawer
resource "azurerm_role_assignment" "apply_state" {
  scope                = azurerm_storage_container.tfstate.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.tf_apply.principal_id
  principal_type       = "ServicePrincipal"
}
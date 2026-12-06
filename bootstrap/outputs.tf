output "tenant_id" {
  description = "Entra tenant (the 'school district')"
  value       = data.azurerm_client_config.current.tenant_id
}

output "subscription_id" {
  description = "Subscription (the 'school')"
  value       = data.azurerm_subscription.current.subscription_id
}

output "plan_client_id" {
  description = "Login name of the plan robot (for PRs and drift)"
  value       = azurerm_user_assigned_identity.tf_plan.client_id
}

output "apply_client_id" {
  description = "Login name of the apply robot (for the lab environment)"
  value       = azurerm_user_assigned_identity.tf_apply.client_id
}

output "state_resource_group" {
  value = azurerm_resource_group.tfstate.name
}

output "state_storage_account" {
  value = azurerm_storage_account.tfstate.name
}

output "state_container" {
  value = azurerm_storage_container.tfstate.name
}
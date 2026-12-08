output "resource_group_name" {
  description = "Resource group of lab 3"
  value       = azurerm_resource_group.lab3.name
}

output "website_url" {
  description = "URL of the status page"
  value       = azurerm_storage_account.app.primary_web_endpoint
}

output "function_app_name" {
  description = "Name of the function app (used by the pipeline to deploy the code)"
  value       = azurerm_function_app_flex_consumption.checker.name
}

output "log_analytics_workspace_name" {
  description = "Workspace that receives the logs of the function"
  value       = azurerm_log_analytics_workspace.main.name
}

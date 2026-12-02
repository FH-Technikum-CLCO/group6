output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.lab2.name
}

output "storage_account_name" {
  description = "Name of the storage account"
  value       = azurerm_storage_account.lab2.name
}

output "blob_endpoint" {
  description = "Blob service endpoint of the storage account"
  value       = azurerm_storage_account.lab2.primary_blob_endpoint
}

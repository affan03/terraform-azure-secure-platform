output "storage_account_id" {
  description = "ID of the storage account"
  value       = azurerm_storage_account.main.id
}

output "storage_account_name" {
  description = "Name of the storage account"
  value       = azurerm_storage_account.main.name
}

output "storage_account_primary_endpoint" {
  description = "Primary endpoint for blob storage"
  value       = azurerm_storage_account.main.primary_blob_endpoint
}

output "storage_account_primary_connection_string" {
  description = "Primary connection string (sensitive)"
  value       = azurerm_storage_account.main.primary_connection_string
  sensitive   = true
}

output "storage_account_primary_access_key" {
  description = "Primary access key (sensitive)"
  value       = azurerm_storage_account.main.primary_access_key
  sensitive   = true
}

output "storage_account_managed_identity_principal_id" {
  description = "Principal ID of the managed identity"
  value       = azurerm_storage_account.main.identity[0].principal_id
}

output "storage_account_managed_identity_tenant_id" {
  description = "Tenant ID of the managed identity"
  value       = azurerm_storage_account.main.identity[0].tenant_id
}

output "private_endpoint_blob_id" {
  description = "ID of the blob private endpoint"
  value       = try(azurerm_private_endpoint.blob[0].id, null)
}

output "private_endpoint_file_id" {
  description = "ID of the file private endpoint"
  value       = try(azurerm_private_endpoint.file[0].id, null)
}

output "private_endpoint_blob_ip" {
  description = "Private IP of the blob endpoint"
  value       = try(azurerm_private_endpoint.blob[0].private_ip_address, null)
}

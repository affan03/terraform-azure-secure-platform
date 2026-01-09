output "resource_group_name" {
  description = "Name of the resource group"
  value       = module.networking.resource_group_name
}

output "resource_group_location" {
  description = "Location of the resource group"
  value       = module.networking.resource_group_location
}

output "virtual_network_id" {
  description = "ID of the virtual network"
  value       = module.networking.virtual_network_id
}

output "virtual_network_name" {
  description = "Name of the virtual network"
  value       = module.networking.virtual_network_name
}

output "subnet_ids" {
  description = "Map of subnet IDs"
  value       = module.networking.subnet_ids
}

output "storage_account_id" {
  description = "ID of the storage account"
  value       = module.storage.storage_account_id
}

output "storage_account_name" {
  description = "Name of the storage account"
  value       = module.storage.storage_account_name
}

output "storage_account_primary_endpoint" {
  description = "Primary endpoint for blob storage"
  value       = module.storage.storage_account_primary_endpoint
}

output "storage_account_private_endpoint_blob_ip" {
  description = "Private IP of the blob endpoint"
  value       = module.storage.private_endpoint_blob_ip
}

output "key_vault_id" {
  description = "ID of the Key Vault"
  value       = module.key_vault.key_vault_id
}

output "key_vault_name" {
  description = "Name of the Key Vault"
  value       = module.key_vault.key_vault_name
}

output "key_vault_uri" {
  description = "URI of the Key Vault"
  value       = module.key_vault.key_vault_uri
}

output "key_vault_private_endpoint_ip" {
  description = "Private IP of the Key Vault endpoint"
  value       = module.key_vault.private_endpoint_ip
}

output "app_service_id" {
  description = "ID of the App Service"
  value       = module.app_service.app_service_id
}

output "app_service_name" {
  description = "Name of the App Service"
  value       = module.app_service.app_service_name
}

output "app_service_default_hostname" {
  description = "Default hostname of the App Service"
  value       = module.app_service.app_service_default_hostname
}

output "app_service_managed_identity_principal_id" {
  description = "Principal ID of the App Service managed identity"
  value       = module.app_service.app_service_managed_identity_principal_id
}

output "app_service_private_endpoint_ip" {
  description = "Private IP of the App Service endpoint"
  value       = module.app_service.private_endpoint_ip
}

output "private_dns_zone_names" {
  description = "Map of Private DNS zone names"
  value       = module.networking.private_dns_zone_names
}

output "rbac_role_assignment_ids" {
  description = "Map of RBAC role assignment IDs"
  value       = module.rbac.role_assignment_ids
}

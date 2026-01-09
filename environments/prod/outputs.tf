output "resource_group_name" {
  value = module.secure_platform.resource_group_name
}

output "app_service_url" {
  value = "https://${module.secure_platform.app_service_default_hostname}"
}

output "key_vault_uri" {
  value = module.secure_platform.key_vault_uri
}

output "storage_account_name" {
  value = module.secure_platform.storage_account_name
}

output "app_service_managed_identity_principal_id" {
  value     = module.secure_platform.app_service_managed_identity_principal_id
  sensitive = false
}

output "key_vault_id" {
  description = "ID of the Key Vault"
  value       = azurerm_key_vault.main.id
}

output "key_vault_name" {
  description = "Name of the Key Vault"
  value       = azurerm_key_vault.main.name
}

output "key_vault_uri" {
  description = "URI of the Key Vault"
  value       = azurerm_key_vault.main.vault_uri
}

output "key_vault_tenant_id" {
  description = "Tenant ID of the Key Vault"
  value       = azurerm_key_vault.main.tenant_id
}

output "private_endpoint_id" {
  description = "ID of the private endpoint"
  value       = try(azurerm_private_endpoint.main[0].id, null)
}

output "private_endpoint_ip" {
  description = "Private IP of the endpoint"
  value       = try(azurerm_private_endpoint.main[0].private_ip_address, null)
}

output "secret_ids" {
  description = "Map of secret IDs"
  value       = { for k, v in azurerm_key_vault_secret.secrets : k => v.id }
}

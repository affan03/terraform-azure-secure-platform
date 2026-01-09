output "app_service_id" {
  description = "ID of the App Service"
  value       = var.os_type == "Linux" ? azurerm_linux_web_app.main[0].id : azurerm_windows_web_app.main[0].id
}

output "app_service_name" {
  description = "Name of the App Service"
  value       = var.os_type == "Linux" ? azurerm_linux_web_app.main[0].name : azurerm_windows_web_app.main[0].name
}

output "app_service_default_hostname" {
  description = "Default hostname of the App Service"
  value       = var.os_type == "Linux" ? azurerm_linux_web_app.main[0].default_hostname : azurerm_windows_web_app.main[0].default_hostname
}

output "app_service_managed_identity_principal_id" {
  description = "Principal ID of the managed identity"
  value       = var.os_type == "Linux" ? azurerm_linux_web_app.main[0].identity[0].principal_id : azurerm_windows_web_app.main[0].identity[0].principal_id
}

output "app_service_managed_identity_tenant_id" {
  description = "Tenant ID of the managed identity"
  value       = var.os_type == "Linux" ? azurerm_linux_web_app.main[0].identity[0].tenant_id : azurerm_windows_web_app.main[0].identity[0].tenant_id
}

output "service_plan_id" {
  description = "ID of the App Service Plan"
  value       = azurerm_service_plan.main.id
}

output "private_endpoint_id" {
  description = "ID of the private endpoint"
  value       = try(azurerm_private_endpoint.main[0].id, null)
}

output "private_endpoint_ip" {
  description = "Private IP of the endpoint"
  value       = try(azurerm_private_endpoint.main[0].private_ip_address, null)
}

output "vnet_integration_id" {
  description = "ID of the VNet integration"
  value       = try(azurerm_app_service_virtual_network_swift_connection.main[0].id, azurerm_app_service_virtual_network_swift_connection.main_windows[0].id, null)
}

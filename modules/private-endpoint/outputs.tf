output "private_endpoint_id" {
  description = "ID of the private endpoint"
  value       = azurerm_private_endpoint.main.id
}

output "private_endpoint_name" {
  description = "Name of the private endpoint"
  value       = azurerm_private_endpoint.main.name
}

output "private_endpoint_ip" {
  description = "Private IP address of the endpoint"
  value       = azurerm_private_endpoint.main.private_ip_address
}

output "private_endpoint_nic_id" {
  description = "Network interface ID of the private endpoint"
  value       = azurerm_private_endpoint.main.network_interface[0].id
}

output "dns_record_id" {
  description = "ID of the DNS A record (if created)"
  value       = try(azurerm_private_dns_a_record.dns_record[0].id, null)
}

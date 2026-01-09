output "role_assignment_ids" {
  description = "Map of role assignment IDs"
  value       = { for k, v in azurerm_role_assignment.assignments : k => v.id }
}

output "custom_role_assignment_ids" {
  description = "Map of custom role assignment IDs"
  value       = { for k, v in azurerm_role_assignment.custom : k => v.id }
}

terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}
resource "azurerm_role_assignment" "assignments" {
  for_each = {
    for assignment in var.role_assignments : "${assignment.principal_id}-${assignment.role_definition_name}-${assignment.scope}" => assignment
  }

  scope                = each.value.scope
  role_definition_name = each.value.role_definition_name
  principal_id         = each.value.principal_id
  description          = lookup(each.value, "description", null)
  condition            = lookup(each.value, "condition", null)
  condition_version    = lookup(each.value, "condition_version", null)
}
resource "azurerm_role_assignment" "custom" {
  for_each = var.custom_role_assignments

  scope                = each.value.scope
  role_definition_id   = each.value.role_definition_id
  principal_id         = each.value.principal_id
  description          = lookup(each.value, "description", null)
  condition            = lookup(each.value, "condition", null)
  condition_version    = lookup(each.value, "condition_version", null)
}

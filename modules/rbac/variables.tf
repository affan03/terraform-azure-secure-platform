variable "role_assignments" {
  description = "List of role assignments"
  type = list(object({
    principal_id         = string
    role_definition_name = string
    scope                = string
    description          = optional(string)
    condition            = optional(string)
    condition_version    = optional(string)
  }))
  default = []
}

variable "custom_role_assignments" {
  description = "Map of custom role assignments by role definition ID"
  type = map(object({
    principal_id       = string
    role_definition_id = string
    scope              = string
    description        = optional(string)
    condition          = optional(string)
    condition_version  = optional(string)
  }))
  default = {}
}

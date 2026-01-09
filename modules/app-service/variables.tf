variable "name_prefix" {
  description = "Prefix for App Service name"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "os_type" {
  description = "OS type (Linux or Windows)"
  type        = string
  validation {
    condition     = contains(["Linux", "Windows"], var.os_type)
    error_message = "OS type must be either Linux or Windows"
  }
}

variable "sku_name" {
  description = "SKU name for App Service Plan"
  type        = string
  default     = "P1v3"
}

variable "zone_balancing_enabled" {
  description = "Enable zone balancing"
  type        = bool
  default     = false
}

variable "always_on" {
  description = "Always on setting"
  type        = bool
  default     = true
}

variable "application_stack" {
  description = "Application stack configuration"
  type = object({
    docker_image_name        = optional(string)
    docker_registry_url      = optional(string)
    docker_registry_username = optional(string)
    docker_registry_password = optional(string)
    dotnet_version           = optional(string)
    node_version             = optional(string)
    python_version           = optional(string)
    php_version              = optional(string)
    java_version             = optional(string)
    java_server              = optional(string)
    java_server_version      = optional(string)
  })
  default = {}
}

variable "app_settings" {
  description = "Map of app settings"
  type        = map(string)
  default     = {}
}

variable "connection_strings" {
  description = "Map of connection strings"
  type = map(object({
    value = string
    type  = string
  }))
  default = {}
}

variable "vnet_integration_subnet_id" {
  description = "Subnet ID for VNet integration"
  type        = string
  default     = null
}

variable "enable_private_endpoint" {
  description = "Enable private endpoint for App Service"
  type        = bool
  default     = true
}

variable "private_endpoint_subnet_id" {
  description = "Subnet ID for private endpoint"
  type        = string
  default     = null
}

variable "private_dns_zone_id" {
  description = "Private DNS zone ID for app endpoint"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

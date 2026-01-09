variable "name_prefix" {
  description = "Prefix for all resource names"
  type        = string
  default     = "secure-platform"
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "rg-secure-platform"
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "eastus"
}

variable "address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "app_subnet_address_prefixes" {
  description = "Address prefixes for the app subnet"
  type        = list(string)
  default     = ["10.0.1.0/24"]
}

variable "endpoint_subnet_address_prefixes" {
  description = "Address prefixes for the private endpoint subnet"
  type        = list(string)
  default     = ["10.0.2.0/24"]
}

variable "private_dns_zones" {
  description = "List of private DNS zones to create"
  type        = list(string)
  default = [
    "privatelink.blob.core.windows.net",
    "privatelink.file.core.windows.net",
    "privatelink.vaultcore.azure.net",
    "privatelink.azurewebsites.net"
  ]
}
variable "storage_account_tier" {
  description = "Storage account tier"
  type        = string
  default     = "Standard"
}

variable "storage_account_replication_type" {
  description = "Storage account replication type"
  type        = string
  default     = "LRS"
}

variable "storage_shared_access_key_enabled" {
  description = "Enable shared access keys for storage account"
  type        = bool
  default     = true
}

variable "storage_public_network_access_enabled" {
  description = "Enable public network access for storage account"
  type        = bool
  default     = false
}

variable "storage_containers" {
  description = "List of storage containers to create"
  type        = list(string)
  default     = ["app-data", "logs"]
}

variable "storage_allowed_ips" {
  description = "Allowed IP addresses for storage account"
  type        = list(string)
  default     = []
}
variable "key_vault_sku" {
  description = "SKU for Key Vault"
  type        = string
  default     = "standard"
}

variable "key_vault_soft_delete_retention_days" {
  description = "Soft delete retention days for Key Vault"
  type        = number
  default     = 90
}

variable "key_vault_purge_protection_enabled" {
  description = "Enable purge protection for Key Vault"
  type        = bool
  default     = true
}

variable "key_vault_public_network_access_enabled" {
  description = "Enable public network access for Key Vault"
  type        = bool
  default     = false
}

variable "key_vault_allowed_ips" {
  description = "Allowed IP addresses for Key Vault"
  type        = list(string)
  default     = []
}

variable "key_vault_secrets" {
  description = "Map of secrets to create in Key Vault"
  type        = map(string)
  default     = {}
  sensitive   = true
}
variable "app_service_os_type" {
  description = "OS type for App Service"
  type        = string
  default     = "Linux"
  validation {
    condition     = contains(["Linux", "Windows"], var.app_service_os_type)
    error_message = "OS type must be either Linux or Windows"
  }
}

variable "app_service_sku_name" {
  description = "SKU name for App Service Plan"
  type        = string
  default     = "P1v3"
}

variable "app_service_zone_balancing" {
  description = "Enable zone balancing for App Service Plan"
  type        = bool
  default     = false
}

variable "app_service_application_stack" {
  description = "Application stack configuration for App Service"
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
  default = {
    node_version = "18-lts"
  }
}

variable "app_service_app_settings" {
  description = "App settings for App Service"
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    Environment = "production"
    ManagedBy   = "Terraform"
    Purpose     = "Secure Azure Platform"
  }
}

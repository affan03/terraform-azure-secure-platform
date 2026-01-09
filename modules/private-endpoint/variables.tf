variable "name_prefix" {
  description = "Prefix for resource naming"
  type        = string
}

variable "location" {
  description = "Azure region for the private endpoint"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet for the private endpoint"
  type        = string
}

variable "private_connection_resource_id" {
  description = "Resource ID of the service to connect to"
  type        = string
}

variable "subresource_names" {
  description = "Subresource names for the private connection (e.g., ['blob', 'file'] for storage)"
  type        = list(string)
}

variable "private_dns_zone_id" {
  description = "ID of the private DNS zone for automatic DNS registration"
  type        = string
  default     = null
}

variable "dns_record_name" {
  description = "Custom DNS record name (optional)"
  type        = string
  default     = null
}

variable "create_dns_record" {
  description = "Whether to create a custom DNS A record"
  type        = bool
  default     = false
}

variable "is_manual_connection" {
  description = "Whether the connection is manual (requires approval)"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

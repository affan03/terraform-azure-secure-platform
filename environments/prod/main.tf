module "secure_platform" {
  source = "../../"

  name_prefix         = "prod-secure-platform"
  resource_group_name = "rg-prod-secure-platform"
  location            = "eastus"

  address_space                = ["10.2.0.0/16"]
  app_subnet_address_prefixes  = ["10.2.1.0/24"]
  endpoint_subnet_address_prefixes = ["10.2.2.0/24"]

  storage_account_tier              = "Standard"
  storage_account_replication_type  = "ZRS"
  storage_public_network_access_enabled = false
  storage_containers                = ["app-data", "logs", "backups"]

  key_vault_sku                   = "premium"
  key_vault_purge_protection_enabled = true
  key_vault_public_network_access_enabled = false

  app_service_os_type    = "Linux"
  app_service_sku_name   = "P1v3"
  app_service_zone_balancing = true
  app_service_application_stack = {
    node_version = "18-lts"
  }

  app_service_app_settings = {
    "WEBSITE_ENABLE_SYNC_UPDATE_SITE" = "true"
    "SCM_DO_BUILD_DURING_DEPLOYMENT"  = "true"
    "ENVIRONMENT"                     = "production"
  }

  tags = {
    Environment = "production"
    ManagedBy   = "Terraform"
    Purpose     = "Secure Azure Platform - Production"
    CostCenter  = "Operations"
    Compliance  = "SOC2"
  }
}

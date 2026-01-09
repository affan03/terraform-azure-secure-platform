module "secure_platform" {
  source = "../../"

  name_prefix         = "dev-secure-platform"
  resource_group_name = "rg-dev-secure-platform"
  location            = "eastus"

  address_space                = ["10.1.0.0/16"]
  app_subnet_address_prefixes  = ["10.1.1.0/24"]
  endpoint_subnet_address_prefixes = ["10.1.2.0/24"]

  storage_account_tier              = "Standard"
  storage_account_replication_type  = "LRS"
  storage_public_network_access_enabled = false
  storage_containers                = ["app-data", "logs", "dev-artifacts"]

  key_vault_sku                   = "standard"
  key_vault_purge_protection_enabled = false
  key_vault_public_network_access_enabled = false

  app_service_os_type    = "Linux"
  app_service_sku_name   = "B1"
  app_service_application_stack = {
    node_version = "18-lts"
  }

  app_service_app_settings = {
    "WEBSITE_ENABLE_SYNC_UPDATE_SITE" = "true"
    "SCM_DO_BUILD_DURING_DEPLOYMENT"  = "true"
  }

  tags = {
    Environment = "development"
    ManagedBy   = "Terraform"
    Purpose     = "Secure Azure Platform - Dev"
    CostCenter  = "Development"
  }
}

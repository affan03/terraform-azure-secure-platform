module "networking" {
  source = "./modules/networking"

  name_prefix         = var.name_prefix
  resource_group_name = var.resource_group_name
  location            = var.location
  address_space       = var.address_space

  subnets = {
    app_subnet = {
      address_prefixes          = var.app_subnet_address_prefixes
      service_endpoints         = ["Microsoft.Storage", "Microsoft.KeyVault", "Microsoft.Web"]
      private_endpoint_enabled  = true
      nsg_rules = [
        {
          name                       = "AllowVNetInbound"
          priority                   = 1000
          direction                  = "Inbound"
          access                     = "Allow"
          protocol                   = "*"
          source_port_range          = "*"
          destination_port_range     = "*"
          source_address_prefix      = "VirtualNetwork"
          destination_address_prefix = "VirtualNetwork"
        },
        {
          name                       = "AllowAzureLoadBalancerInbound"
          priority                   = 1001
          direction                  = "Inbound"
          access                     = "Allow"
          protocol                   = "*"
          source_port_range          = "*"
          destination_port_range     = "*"
          source_address_prefix      = "AzureLoadBalancer"
          destination_address_prefix = "*"
        },
        {
          name                       = "DenyAllInbound"
          priority                   = 4096
          direction                  = "Inbound"
          access                     = "Deny"
          protocol                   = "*"
          source_port_range          = "*"
          destination_port_range     = "*"
          source_address_prefix      = "*"
          destination_address_prefix = "*"
        }
      ]
    }
    endpoint_subnet = {
      address_prefixes          = var.endpoint_subnet_address_prefixes
      service_endpoints         = []
      private_endpoint_enabled  = true
      nsg_rules                 = []
    }
  }

  private_dns_zones = var.private_dns_zones

  tags = var.tags
}
module "storage" {
  source = "./modules/storage"

  name_prefix         = "${var.name_prefix}-st"
  resource_group_name = module.networking.resource_group_name
  location            = module.networking.resource_group_location

  account_tier             = var.storage_account_tier
  account_replication_type = var.storage_account_replication_type
  shared_access_key_enabled = var.storage_shared_access_key_enabled
  public_network_access_enabled = var.storage_public_network_access_enabled

  containers = var.storage_containers

  enable_private_endpoint    = true
  private_endpoint_subnet_id = module.networking.subnet_ids["endpoint_subnet"]
  private_dns_zone_id        = module.networking.private_dns_zone_ids["privatelink.blob.core.windows.net"]

  network_rules = {
    default_action             = "Deny"
    ip_rules                   = var.storage_allowed_ips
    virtual_network_subnet_ids = [module.networking.subnet_ids["app_subnet"]]
    bypass                     = ["AzureServices"]
  }

  tags = var.tags
}
module "key_vault" {
  source = "./modules/key-vault"

  name_prefix         = "${var.name_prefix}-kv"
  resource_group_name = module.networking.resource_group_name
  location            = module.networking.resource_group_location
  tenant_id           = data.azurerm_client_config.current.tenant_id

  sku_name                   = var.key_vault_sku
  soft_delete_retention_days = var.key_vault_soft_delete_retention_days
  purge_protection_enabled   = var.key_vault_purge_protection_enabled
  public_network_access_enabled = var.key_vault_public_network_access_enabled

  enable_private_endpoint    = true
  private_endpoint_subnet_id = module.networking.subnet_ids["endpoint_subnet"]
  private_dns_zone_id        = module.networking.private_dns_zone_ids["privatelink.vaultcore.azure.net"]

  network_acls = {
    default_action             = "Deny"
    bypass                     = "AzureServices"
    ip_rules                   = var.key_vault_allowed_ips
    virtual_network_subnet_ids = [module.networking.subnet_ids["app_subnet"]]
  }
  access_policies = [
    {
      tenant_id               = data.azurerm_client_config.current.tenant_id
      object_id               = data.azurerm_client_config.current.object_id
      key_permissions         = ["Get", "List", "Create", "Update", "Delete", "Recover", "Backup", "Restore"]
      secret_permissions      = ["Get", "List", "Set", "Delete", "Recover", "Backup", "Restore"]
      certificate_permissions = ["Get", "List", "Create", "Update", "Delete", "Recover", "Backup", "Restore", "Import"]
      storage_permissions     = []
    }
  ]

  secrets = var.key_vault_secrets

  tags = var.tags
}
module "app_service" {
  source = "./modules/app-service"

  name_prefix         = var.name_prefix
  resource_group_name = module.networking.resource_group_name
  location            = module.networking.resource_group_location

  os_type             = var.app_service_os_type
  sku_name            = var.app_service_sku_name
  zone_balancing_enabled = var.app_service_zone_balancing

  application_stack = var.app_service_application_stack
  app_settings      = var.app_service_app_settings

  vnet_integration_subnet_id = module.networking.subnet_ids["app_subnet"]

  enable_private_endpoint    = true
  private_endpoint_subnet_id = module.networking.subnet_ids["endpoint_subnet"]
  private_dns_zone_id        = module.networking.private_dns_zone_ids["privatelink.azurewebsites.net"]

  tags = var.tags
}
module "rbac" {
  source = "./modules/rbac"

  role_assignments = [
    {
      principal_id         = module.app_service.app_service_managed_identity_principal_id
      role_definition_name = "Key Vault Secrets User"
      scope                = module.key_vault.key_vault_id
      description          = "Allow App Service to read secrets from Key Vault"
    },
    {
      principal_id         = module.app_service.app_service_managed_identity_principal_id
      role_definition_name = "Storage Blob Data Contributor"
      scope                = module.storage.storage_account_id
      description          = "Allow App Service to access storage account"
    }
  ]

  depends_on = [
    module.app_service,
    module.key_vault,
    module.storage
  ]
}

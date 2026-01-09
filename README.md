# Secure Azure Platform with Terraform

A comprehensive Terraform project demonstrating secure Azure architecture with Private Endpoints, DNS, RBAC, and Managed Identities. Built with platform engineering principles and reusable modules.

## 🏗️ Architecture Overview

This project implements a secure, production-ready Azure infrastructure that includes:

- **Private Endpoints** for all Azure services (Storage, Key Vault, App Service)
- **Private DNS Zones** for seamless private endpoint resolution
- **RBAC (Role-Based Access Control)** with Managed Identities
- **Network Security Groups (NSGs)** with least-privilege access rules
- **Reusable Terraform Modules** following platform engineering best practices
- **Multi-environment support** (Dev/Prod) with environment-specific configurations

### Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                        Resource Group                           │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │              Virtual Network (10.0.0.0/16)               │  │
│  ├──────────────────────────────────────────────────────────┤  │
│  │                                                          │  │
│  │  ┌──────────────────┐    ┌──────────────────────┐      │  │
│  │  │   App Subnet     │    │  Endpoint Subnet     │      │  │
│  │  │   (10.0.1.0/24)  │    │  (10.0.2.0/24)       │      │  │
│  │  │                  │    │                      │      │  │
│  │  │  ┌────────────┐  │    │  ┌────────────────┐ │      │  │
│  │  │  │ App Service│◄─┼────┼──┤ Private        │ │      │  │
│  │  │  │ (Managed   │  │    │  │ Endpoints      │ │      │  │
│  │  │  │ Identity)  │  │    │  │ - Storage      │ │      │  │
│  │  │  └────────────┘  │    │  │ - Key Vault    │ │      │  │
│  │  │       │          │    │  │ - App Service  │ │      │  │
│  │  │       │ (RBAC)   │    │  └────────────────┘ │      │  │
│  │  │       ▼          │    │           │         │      │  │
│  │  └──────────────────┘    └───────────┼─────────┘      │  │
│  │                                       │                │  │
│  └───────────────────────────────────────┼────────────────┘  │
│                                           │                   │
│  ┌───────────────────────────────────────┴───────────────┐  │
│  │           Private DNS Zones                           │  │
│  │  - privatelink.blob.core.windows.net                  │  │
│  │  - privatelink.vaultcore.azure.net                    │  │
│  │  - privatelink.azurewebsites.net                      │  │
│  └───────────────────────────────────────────────────────┘  │
│                                                              │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐        │
│  │   Storage   │  │  Key Vault  │  │App Service  │        │
│  │   Account   │  │             │  │  Plan       │        │
│  │             │  │             │  │             │        │
│  │ (Private    │  │ (Private    │  │ (VNet       │        │
│  │  Endpoint)  │  │  Endpoint)  │  │  Integrated)│        │
│  └─────────────┘  └─────────────┘  └─────────────┘        │
│                                                              │
└──────────────────────────────────────────────────────────────┘

Key Features:
- All services use Private Endpoints (no public internet)
- Managed Identities for authentication (no secrets)
- RBAC role assignments for fine-grained access
- NSG rules for network-level security
- Private DNS zones for seamless resolution
```

## 📁 Project Structure

```
.
├── main.tf                          # Root module configuration
├── variables.tf                     # Root module variables
├── outputs.tf                       # Root module outputs
├── terraform.tfvars.example         # Example variables file
├── README.md                        # This file
├── modules/                         # Reusable Terraform modules
│   ├── networking/                  # Network infrastructure module
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── private-endpoint/            # Generic private endpoint module
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── storage/                     # Storage account module with private endpoint
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── key-vault/                   # Key Vault module with private endpoint
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── app-service/                 # App Service module with managed identity
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── rbac/                        # RBAC role assignments module
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
└── environments/                    # Environment-specific configurations
    ├── dev/
    │   ├── main.tf
    │   └── outputs.tf
    └── prod/
        ├── main.tf
        └── outputs.tf
```

## 🔐 Security Features

### Private Endpoints
- All Azure services (Storage, Key Vault, App Service) are accessible only through private endpoints
- Private endpoints are deployed in a dedicated subnet
- Traffic never leaves the Azure backbone network

### Private DNS Zones
- Automatic DNS resolution for private endpoints
- Seamless integration with Azure Private DNS
- Zones configured for:
  - `privatelink.blob.core.windows.net` (Storage)
  - `privatelink.vaultcore.azure.net` (Key Vault)
  - `privatelink.azurewebsites.net` (App Service)

### Network Security
- Network Security Groups with least-privilege rules
- Dedicated subnets for applications and private endpoints
- Service endpoints for optimized routing
- Public network access disabled on storage and Key Vault

### RBAC with Managed Identities
- System-assigned managed identities for all services
- Role assignments using managed identities (no secrets)
- App Service can access Key Vault and Storage without credentials
- Built-in roles: `Key Vault Secrets User`, `Storage Blob Data Contributor`

### Key Vault Security
- Purge protection enabled (production)
- Soft delete with 90-day retention
- Network ACLs restricting access to specific subnets
- Access policies for authorized principals only

## 🚀 Getting Started

### Prerequisites

- [Terraform](https://www.terraform.io/downloads) >= 1.0
- [Azure CLI](https://docs.microsoft.com/cli/azure/install-azure-cli) installed and configured
- Azure subscription with appropriate permissions
- Owner or Contributor role on the subscription

### Authentication

Authenticate with Azure using one of the following methods:

```bash
# Using Azure CLI
az login
az account set --subscription "<subscription-id>"

# Or set environment variables
export ARM_CLIENT_ID="<client-id>"
export ARM_CLIENT_SECRET="<client-secret>"
export ARM_SUBSCRIPTION_ID="<subscription-id>"
export ARM_TENANT_ID="<tenant-id>"
```

### Usage

#### Option 1: Using the Root Module Directly

1. Copy the example variables file:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

2. Customize `terraform.tfvars` with your values

3. Initialize Terraform:
   ```bash
   terraform init
   ```

4. Plan the deployment:
   ```bash
   terraform plan
   ```

5. Apply the configuration:
   ```bash
   terraform apply
   ```

#### Option 2: Using Environment-Specific Configurations

1. Navigate to the environment directory:
   ```bash
   cd environments/dev  # or prod
   ```

2. Initialize Terraform:
   ```bash
   terraform init
   ```

3. Plan and apply:
   ```bash
   terraform plan
   terraform apply
   ```

### Module Usage Examples

#### Using the Networking Module

```hcl
module "networking" {
  source = "./modules/networking"

  name_prefix         = "my-platform"
  resource_group_name = "rg-networking"
  location            = "eastus"
  address_space       = ["10.0.0.0/16"]

  subnets = {
    app_subnet = {
      address_prefixes         = ["10.0.1.0/24"]
      service_endpoints        = ["Microsoft.Storage", "Microsoft.KeyVault"]
      private_endpoint_enabled = true
    }
  }

  private_dns_zones = [
    "privatelink.blob.core.windows.net",
    "privatelink.vaultcore.azure.net"
  ]
}
```

#### Using the Storage Module with Private Endpoint

```hcl
module "storage" {
  source = "./modules/storage"

  name_prefix         = "mystorage"
  resource_group_name = "rg-storage"
  location            = "eastus"

  enable_private_endpoint    = true
  private_endpoint_subnet_id = module.networking.subnet_ids["endpoint_subnet"]
  private_dns_zone_id        = module.networking.private_dns_zone_ids["privatelink.blob.core.windows.net"]

  public_network_access_enabled = false
}
```

#### Using the RBAC Module

```hcl
module "rbac" {
  source = "./modules/rbac"

  role_assignments = [
    {
      principal_id         = azurerm_app_service.example.identity[0].principal_id
      role_definition_name = "Key Vault Secrets User"
      scope                = azurerm_key_vault.example.id
      description          = "Allow app service to read secrets"
    }
  ]
}
```

## 📊 What Gets Deployed

### Infrastructure Components

1. **Resource Group** - Centralized resource management
2. **Virtual Network** - Isolated network environment
3. **Subnets**:
   - App Subnet: For application workloads
   - Endpoint Subnet: For private endpoints
4. **Network Security Groups** - Firewall rules for network traffic
5. **Private DNS Zones** - DNS resolution for private endpoints
6. **Storage Account** - With private endpoint and managed identity
7. **Key Vault** - With private endpoint, purge protection, and network ACLs
8. **App Service Plan** - Linux/Windows hosting plan
9. **App Service** - With managed identity and VNet integration
10. **Private Endpoints** - For Storage, Key Vault, and App Service
11. **RBAC Role Assignments** - Managed identity permissions

## 🔧 Module Details

### Networking Module
- Creates VNet with configurable address space
- Creates subnets with NSG rules
- Sets up Private DNS zones and VNet links
- Configures service endpoints

### Private Endpoint Module
- Generic module for creating private endpoints
- Automatic DNS zone group configuration
- Supports custom DNS records

### Storage Module
- Creates storage account with security best practices
- Implements private endpoints for blob and file services
- Configures managed identity
- Sets up network rules and service endpoints

### Key Vault Module
- Implements security best practices (purge protection, soft delete)
- Configures private endpoint
- Sets up access policies and network ACLs
- Supports RBAC role assignments for managed identities

### App Service Module
- Supports both Linux and Windows
- Configures managed identity
- Implements VNet integration
- Sets up private endpoint for secure access

### RBAC Module
- Centralized role assignment management
- Supports both built-in and custom roles
- Works seamlessly with managed identities

## 🎯 Platform Engineering Principles

This project demonstrates:

1. **Modularity**: Reusable modules that can be composed in different ways
2. **Consistency**: Standardized patterns across all resources
3. **Security First**: Default secure configurations
4. **Scalability**: Easy to extend and modify
5. **Documentation**: Comprehensive README and inline comments
6. **Environment Parity**: Same modules, different configurations
7. **Infrastructure as Code**: Fully declarative and version-controlled

## 🔍 Key Outputs

After deployment, you'll get:

- Resource group information
- Virtual network and subnet IDs
- Storage account details and private endpoint IPs
- Key Vault URI and private endpoint IPs
- App Service hostname and managed identity principal ID
- Private DNS zone names
- RBAC role assignment IDs

## 🧹 Cleanup

To destroy all resources:

```bash
terraform destroy
```

**Note**: Key Vault with purge protection cannot be immediately deleted. You'll need to disable purge protection first or wait for the soft-delete retention period.

## 📝 Best Practices Demonstrated

- ✅ **Least Privilege**: Network and RBAC permissions are minimal
- ✅ **Zero Trust**: Private endpoints, no public access
- ✅ **Managed Identities**: No secrets in code or configuration
- ✅ **Defense in Depth**: Multiple layers of security (network, RBAC, encryption)
- ✅ **Disaster Recovery**: Soft delete and retention policies
- ✅ **Monitoring Ready**: Tags and naming conventions for tracking
- ✅ **Cost Optimization**: Configurable SKUs and replication options

## 🔄 Extending the Platform

### Adding a New Service

1. Create a new module in `modules/`
2. Implement private endpoint integration
3. Add RBAC role assignments as needed
4. Update root `main.tf` to use the new module

### Adding a New Environment

1. Create a new directory in `environments/`
2. Create `main.tf` that calls the root module
3. Configure environment-specific variables
4. Add environment-specific outputs if needed

## 🤝 Contributing

This is a demonstration project. Feel free to fork and adapt for your needs!

## 📄 License

This project is provided as-is for demonstration purposes.

## 🔗 Additional Resources

- [Azure Private Endpoints Documentation](https://docs.microsoft.com/azure/private-link/private-endpoint-overview)
- [Azure RBAC Documentation](https://docs.microsoft.com/azure/role-based-access-control/)
- [Managed Identities Documentation](https://docs.microsoft.com/azure/active-directory/managed-identities-azure-resources/)
- [Terraform Azure Provider Documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)

---

**Built with ❤️ using Terraform and Azure**

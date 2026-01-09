# Quick Start Guide

This guide will help you deploy the secure Azure platform quickly.

## Prerequisites Check

```bash
# Check Terraform version
terraform version  # Should be >= 1.0

# Check Azure CLI
az --version

# Verify authentication
az account show
```

## Step 1: Authentication

```bash
# Login to Azure
az login

# Set your subscription
az account set --subscription "<your-subscription-id>"

# Verify you have the right permissions
az role assignment list --assignee $(az account show --query user.name -o tsv) --scope /subscriptions/$(az account show --query id -o tsv)
```

## Step 2: Configure Variables

```bash
# Copy the example variables file
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars with your values
# At minimum, update:
# - name_prefix
# - resource_group_name
# - location
```

## Step 3: Initialize Terraform

```bash
# Initialize Terraform (downloads providers)
terraform init

# Optional: Initialize with backend
# cp backend.tf.example backend.tf
# Edit backend.tf with your storage account details
# terraform init -backend-config=backend.tfvars
```

## Step 4: Plan Deployment

```bash
# Review what will be created
terraform plan

# Save the plan for review
terraform plan -out=tfplan
```

## Step 5: Deploy Infrastructure

```bash
# Apply the configuration
terraform apply

# Or use the saved plan
terraform apply tfplan
```

This will create:
- Resource Group
- Virtual Network with 2 subnets
- Network Security Groups
- Private DNS Zones (4 zones)
- Storage Account with Private Endpoint
- Key Vault with Private Endpoint
- App Service Plan and App Service with Private Endpoint
- RBAC role assignments

## Step 6: Verify Deployment

```bash
# View outputs
terraform output

# Test private endpoint connectivity (from Azure VM in the VNet)
# Storage: curl https://<storage-account-name>.blob.core.windows.net
# Key Vault: az keyvault secret list --vault-name <vault-name>
# App Service: curl https://<app-service-name>.azurewebsites.net
```

## Step 7: Using Environment Configurations

For environment-specific deployments:

```bash
# Deploy to Dev
cd environments/dev
terraform init
terraform plan
terraform apply

# Deploy to Prod
cd environments/prod
terraform init
terraform plan
terraform apply
```

## Common Operations

### View Resources

```bash
# List all resources in the resource group
az resource list --resource-group <resource-group-name> --output table

# View App Service
az webapp show --name <app-service-name> --resource-group <resource-group-name>

# View Key Vault
az keyvault show --name <key-vault-name> --resource-group <resource-group-name>
```

### Access Key Vault Secrets

```bash
# List secrets
az keyvault secret list --vault-name <key-vault-name>

# Get a secret
az keyvault secret show --vault-name <key-vault-name> --name <secret-name>
```

### Test Managed Identity

```bash
# Get App Service managed identity principal ID
terraform output app_service_managed_identity_principal_id

# Verify RBAC assignment
az role assignment list --assignee <principal-id> --all
```

## Troubleshooting

### Error: "Subscription not found"
- Ensure you're logged into the correct subscription
- Run: `az account set --subscription "<subscription-id>"`

### Error: "Insufficient permissions"
- Ensure you have Owner or Contributor role
- Check: `az role assignment list --assignee $(az account show --query user.name -o tsv)`

### Error: "Storage account name already taken"
- Storage account names must be globally unique
- The module automatically appends a random suffix, but if it still fails, change `name_prefix` in `terraform.tfvars`

### Error: "Key Vault purge protection prevents deletion"
- Purge protection is enabled in production
- To delete, first set `key_vault_purge_protection_enabled = false` and apply
- Or wait for the soft-delete retention period (90 days by default)

## Cleanup

```bash
# Destroy all resources
terraform destroy

# Confirm when prompted
# Note: Key Vault with purge protection cannot be immediately deleted
```

## Next Steps

- [ ] Configure application code to use managed identities
- [ ] Add monitoring and alerting
- [ ] Set up CI/CD pipelines
- [ ] Review and customize NSG rules
- [ ] Add additional secrets to Key Vault
- [ ] Configure application settings for App Service

## Getting Help

- Check the [main README.md](README.md) for detailed documentation
- Review module-specific documentation in `modules/*/README.md`
- Check Azure documentation for service-specific issues

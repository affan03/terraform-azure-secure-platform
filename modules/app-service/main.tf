terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}
resource "azurerm_service_plan" "main" {
  name                = "${var.name_prefix}-asp"
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = var.os_type
  sku_name            = var.sku_name
  zone_balancing_enabled = var.zone_balancing_enabled

  tags = var.tags
}
resource "azurerm_linux_web_app" "main" {
  count = var.os_type == "Linux" ? 1 : 0

  name                = "${var.name_prefix}-app-${random_string.suffix.result}"
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = azurerm_service_plan.main.id
  identity {
    type = "SystemAssigned"
  }
  site_config {
    always_on                              = var.always_on
    http2_enabled                          = true
    minimum_tls_version                    = "1.2"
    ftps_state                            = "Disabled"
    vnet_route_all_enabled                 = var.vnet_integration_subnet_id != null
    application_stack {
      docker_image_name        = lookup(var.application_stack, "docker_image_name", null)
      docker_registry_url      = lookup(var.application_stack, "docker_registry_url", null)
      docker_registry_username = lookup(var.application_stack, "docker_registry_username", null)
      docker_registry_password = lookup(var.application_stack, "docker_registry_password", null)
      dotnet_version           = lookup(var.application_stack, "dotnet_version", null)
      node_version             = lookup(var.application_stack, "node_version", null)
      python_version           = lookup(var.application_stack, "python_version", null)
      php_version              = lookup(var.application_stack, "php_version", null)
      java_version             = lookup(var.application_stack, "java_version", null)
      java_server              = lookup(var.application_stack, "java_server", null)
      java_server_version      = lookup(var.application_stack, "java_server_version", null)
    }
  }
  app_settings = var.app_settings
  dynamic "connection_string" {
    for_each = var.connection_strings
    content {
      name  = connection_string.key
      value = connection_string.value.value
      type  = connection_string.value.type
    }
  }

  tags = var.tags

  depends_on = [azurerm_service_plan.main, random_string.suffix]
}

resource "azurerm_windows_web_app" "main" {
  count = var.os_type == "Windows" ? 1 : 0

  name                = "${var.name_prefix}-app-${random_string.suffix.result}"
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = azurerm_service_plan.main.id
  identity {
    type = "SystemAssigned"
  }
  site_config {
    always_on           = var.always_on
    http2_enabled       = true
    minimum_tls_version = "1.2"
    ftps_state         = "Disabled"
    application_stack {
      dotnet_version = lookup(var.application_stack, "dotnet_version", null)
      node_version   = lookup(var.application_stack, "node_version", null)
      java_version   = lookup(var.application_stack, "java_version", null)
      java_server    = lookup(var.application_stack, "java_server", null)
    }
  }
  app_settings = var.app_settings
  dynamic "connection_string" {
    for_each = var.connection_strings
    content {
      name  = connection_string.key
      value = connection_string.value.value
      type  = connection_string.value.type
    }
  }

  tags = var.tags

  depends_on = [azurerm_service_plan.main, random_string.suffix]
}
resource "random_string" "suffix" {
  length  = 8
  special = false
  upper   = false
}
resource "azurerm_app_service_virtual_network_swift_connection" "main" {
  count = var.vnet_integration_subnet_id != null && var.os_type == "Linux" ? 1 : 0

  app_service_id = azurerm_linux_web_app.main[0].id
  subnet_id      = var.vnet_integration_subnet_id

  depends_on = [azurerm_linux_web_app.main]
}

resource "azurerm_app_service_virtual_network_swift_connection" "main_windows" {
  count = var.vnet_integration_subnet_id != null && var.os_type == "Windows" ? 1 : 0

  app_service_id = azurerm_windows_web_app.main[0].id
  subnet_id      = var.vnet_integration_subnet_id

  depends_on = [azurerm_windows_web_app.main]
}
resource "azurerm_private_endpoint" "main" {
  count = var.enable_private_endpoint ? 1 : 0

  name                = "${var.name_prefix}-app-pe"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id

  private_service_connection {
    name                           = "${var.name_prefix}-app-psc"
    private_connection_resource_id = var.os_type == "Linux" ? azurerm_linux_web_app.main[0].id : azurerm_windows_web_app.main[0].id
    subresource_names              = ["sites"]
    is_manual_connection           = false
  }

  dynamic "private_dns_zone_group" {
    for_each = var.private_dns_zone_id != null ? [1] : []
    content {
      name                 = "${var.name_prefix}-app-dns-zone-group"
      private_dns_zone_ids = [var.private_dns_zone_id]
    }
  }

  tags = var.tags

  depends_on = [
    azurerm_linux_web_app.main,
    azurerm_windows_web_app.main
  ]
}

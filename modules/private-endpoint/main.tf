terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}
resource "azurerm_private_endpoint" "main" {
  name                = "${var.name_prefix}-pe"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_id

  private_service_connection {
    name                           = "${var.name_prefix}-psc"
    private_connection_resource_id = var.private_connection_resource_id
    subresource_names              = var.subresource_names
    is_manual_connection           = var.is_manual_connection
  }

  dynamic "private_dns_zone_group" {
    for_each = var.private_dns_zone_id != null ? [1] : []
    content {
      name                 = "${var.name_prefix}-dns-zone-group"
      private_dns_zone_ids = [var.private_dns_zone_id]
    }
  }

  tags = var.tags

  depends_on = [var.subnet_id]
}
resource "azurerm_private_dns_a_record" "dns_record" {
  count = var.private_dns_zone_id != null && var.create_dns_record ? 1 : 0

  name                = var.dns_record_name != null ? var.dns_record_name : split(".", split("/", var.private_dns_zone_id)[length(split("/", var.private_dns_zone_id)) - 1])[0]
  zone_name           = basename(var.private_dns_zone_id)
  resource_group_name = var.resource_group_name
  ttl                 = 300
  records             = [azurerm_private_endpoint.main.private_ip_address]

  depends_on = [azurerm_private_endpoint.main]
}

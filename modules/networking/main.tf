terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}
resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location

  tags = var.tags
}
resource "azurerm_virtual_network" "main" {
  name                = "${var.name_prefix}-vnet"
  address_space       = var.address_space
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  tags = var.tags

  depends_on = [azurerm_resource_group.main]
}
resource "azurerm_subnet" "subnets" {
  for_each = var.subnets

  name                 = "${var.name_prefix}-${each.key}-subnet"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = each.value.address_prefixes
  service_endpoints = lookup(each.value, "service_endpoints", [])
  private_endpoint_network_policies_enabled = lookup(each.value, "private_endpoint_enabled", true)

  depends_on = [azurerm_virtual_network.main]
}
resource "azurerm_network_security_group" "nsgs" {
  for_each = var.subnets

  name                = "${var.name_prefix}-${each.key}-nsg"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  dynamic "security_rule" {
    for_each = lookup(each.value, "nsg_rules", [])
    content {
      name                       = security_rule.value.name
      priority                   = security_rule.value.priority
      direction                  = security_rule.value.direction
      access                     = security_rule.value.access
      protocol                   = security_rule.value.protocol
      source_port_range          = lookup(security_rule.value, "source_port_range", null)
      destination_port_range     = lookup(security_rule.value, "destination_port_range", null)
      source_address_prefix      = lookup(security_rule.value, "source_address_prefix", null)
      destination_address_prefix = lookup(security_rule.value, "destination_address_prefix", null)
    }
  }

  tags = var.tags

  depends_on = [azurerm_resource_group.main]
}
resource "azurerm_subnet_network_security_group_association" "nsg_associations" {
  for_each = var.subnets

  subnet_id                 = azurerm_subnet.subnets[each.key].id
  network_security_group_id = azurerm_network_security_group.nsgs[each.key].id

  depends_on = [
    azurerm_subnet.subnets,
    azurerm_network_security_group.nsgs
  ]
}
resource "azurerm_private_dns_zone" "zones" {
  for_each = toset(var.private_dns_zones)

  name                = each.value
  resource_group_name = azurerm_resource_group.main.name

  tags = var.tags

  depends_on = [azurerm_resource_group.main]
}
resource "azurerm_private_dns_zone_virtual_network_link" "vnet_links" {
  for_each = toset(var.private_dns_zones)

  name                  = "${var.name_prefix}-${replace(each.value, ".", "-")}-link"
  resource_group_name   = azurerm_resource_group.main.name
  private_dns_zone_name = azurerm_private_dns_zone.zones[each.value].name
  virtual_network_id    = azurerm_virtual_network.main.id
  registration_enabled  = false

  tags = var.tags

  depends_on = [
    azurerm_private_dns_zone.zones,
    azurerm_virtual_network.main
  ]
}

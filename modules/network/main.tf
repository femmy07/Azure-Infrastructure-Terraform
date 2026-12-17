terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.73.0"
    }
  }
}
variable "rg" {
  type = string
}
variable "location" {
  type = string
}
variable "cidr" {
  type = string
}
variable "tags" {
  type = map(string)
}
module "addressing" {
  source       = "../addressing"
  network_cidr = var.cidr
}
locals {
  ranges = module.addressing.ranges
}
resource "azurerm_virtual_network" "lab" {
  name                = "${var.rg}-vnet"
  resource_group_name = var.rg
  location            = var.location
  address_space       = [var.cidr]
  tags                = var.tags
}
resource "azurerm_subnet" "zone" {
  for_each                        = local.ranges
  name                            = each.key
  resource_group_name             = var.rg
  virtual_network_name            = azurerm_virtual_network.lab.name
  address_prefixes                = [each.value]
  default_outbound_access_enabled = false
  service_endpoints               = []
}
resource "azurerm_network_security_group" "zone" {
  for_each            = local.ranges
  name                = "${var.rg}-${each.key}-nsg"
  location            = var.location
  resource_group_name = var.rg
  tags                = var.tags
}
resource "azurerm_network_security_rule" "deny" {
  for_each                    = local.ranges
  name                        = "deny-other-inbound"
  resource_group_name         = var.rg
  network_security_group_name = azurerm_network_security_group.zone[each.key].name
  priority                    = 4000
  direction                   = "Inbound"
  access                      = "Deny"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
}
resource "azurerm_network_security_rule" "ssh" {
  name                        = "management-ssh"
  resource_group_name         = var.rg
  network_security_group_name = azurerm_network_security_group.zone["workload"].name
  priority                    = 200
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = local.ranges.management
  destination_address_prefix  = local.ranges.workload
}
resource "azurerm_subnet_network_security_group_association" "zone" {
  for_each                  = local.ranges
  subnet_id                 = azurerm_subnet.zone[each.key].id
  network_security_group_id = azurerm_network_security_group.zone[each.key].id
  depends_on                = [azurerm_network_security_rule.deny, azurerm_network_security_rule.ssh]
}
output "workload_id" {
  value      = azurerm_subnet.zone["workload"].id
  depends_on = [azurerm_subnet_network_security_group_association.zone]
}
output "ranges" {
  value = local.ranges
}

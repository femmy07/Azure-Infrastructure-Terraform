locals {
  tags = { Project = var.prefix, Environment = "Lab", ManagedBy = "Terraform" }
}
resource "azurerm_resource_group" "lab" {
  name     = "${var.prefix}-lab-rg"
  location = var.location
  tags     = local.tags
}
module "network" {
  source   = "./modules/network"
  rg       = azurerm_resource_group.lab.name
  location = var.location
  cidr     = var.network_cidr
  tags     = local.tags
}
# An isolated account. No data-plane resources are provisioned here.
resource "azurerm_storage_account" "lab" {
  count                           = var.storage_enabled ? 1 : 0
  name                            = "${var.prefix}${substr(sha256(lower(var.subscription_id)), 0, 10)}"
  resource_group_name             = azurerm_resource_group.lab.name
  location                        = var.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  public_network_access_enabled   = false
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false
  default_to_oauth_authentication = true
  tags                            = local.tags
}
resource "azurerm_network_interface" "lab" {
  count               = var.vm_enabled ? 1 : 0
  name                = "${var.prefix}-nic"
  resource_group_name = azurerm_resource_group.lab.name
  location            = var.location
  ip_configuration {
    name                          = "internal"
    subnet_id                     = module.network.workload_id
    private_ip_address_allocation = "Dynamic"
  }
  tags = local.tags
}
resource "azurerm_linux_virtual_machine" "lab" {
  count                           = var.vm_enabled ? 1 : 0
  name                            = "${var.prefix}-vm"
  resource_group_name             = azurerm_resource_group.lab.name
  location                        = var.location
  size                            = "Standard_B2s"
  admin_username                  = "labadmin"
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.lab[0].id]
  admin_ssh_key {
    username   = "labadmin"
    public_key = trimspace(var.ssh_public_key)
  }
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
  tags = local.tags
}
output "subnets" { value = module.network.ranges }
output "resource_group" { value = azurerm_resource_group.lab.name }
output "vm_private_ip" { value = one(azurerm_network_interface.lab[*].private_ip_address) }
output "storage_name" { value = one(azurerm_storage_account.lab[*].name) }

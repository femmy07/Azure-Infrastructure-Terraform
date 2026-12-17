mock_provider "azurerm" {}
variables {
  subscription_id = "11111111-1111-4111-8111-111111111111"
}
run "baseline" {
  command = plan
  assert {
    condition     = length(azurerm_linux_virtual_machine.lab) == 0 && length(azurerm_network_interface.lab) == 0 && length(azurerm_storage_account.lab) == 0 && output.subnets.workload == "10.42.1.0/24"
    error_message = "Unexpected baseline resource or address."
  }
}
run "isolated_storage" {
  command = plan
  variables { storage_enabled = true }
  assert {
    condition     = !azurerm_storage_account.lab[0].public_network_access_enabled && !azurerm_storage_account.lab[0].shared_access_key_enabled && !azurerm_storage_account.lab[0].allow_nested_items_to_be_public
    error_message = "Storage isolation changed."
  }
}
run "vm_requires_key" {
  command = plan
  variables { vm_enabled = true }
  expect_failures = [var.ssh_public_key]
}
run "bad_name" {
  command = plan
  variables { prefix = "Invalid!" }
  expect_failures = [var.prefix]
}

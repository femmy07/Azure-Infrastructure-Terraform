run "custom" {
  command = plan
  variables { network_cidr = "10.77.0.0/16" }
  assert {
    condition     = output.ranges.management == "10.77.0.0/24" && output.ranges.workload == "10.77.1.0/24"
    error_message = "Expected adjacent non-overlapping subnets."
  }
}
run "reject_public" {
  command = plan
  variables { network_cidr = "8.8.0.0/16" }
  expect_failures = [var.network_cidr]
}
run "reject_host_bits" {
  command = plan
  variables { network_cidr = "10.12.1.0/16" }
  expect_failures = [var.network_cidr]
}
run "reject_bad_octet" {
  command = plan
  variables { network_cidr = "10.256.0.0/16" }
  expect_failures = [var.network_cidr]
}

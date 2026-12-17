variable "network_cidr" {
  type    = string
  default = "10.42.0.0/16"
  validation {
    condition     = can(regex("^10\\.([1-9]?[0-9]|1[0-9]{2}|2[0-4][0-9]|25[0-5])\\.0\\.0/16$", var.network_cidr))
    error_message = "Supply a canonical private 10.x.0.0/16 network."
  }
}
output "ranges" {
  value = { management = cidrsubnet(var.network_cidr, 8, 0), workload = cidrsubnet(var.network_cidr, 8, 1) }
}

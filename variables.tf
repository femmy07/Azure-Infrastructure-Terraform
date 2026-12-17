variable "subscription_id" {
  type        = string
  description = "Explicit target Azure subscription GUID."
  validation {
    condition     = can(regex("^[a-fA-F0-9]{8}(-[a-fA-F0-9]{4}){3}-[a-fA-F0-9]{12}$", var.subscription_id))
    error_message = "Provide a subscription GUID."
  }
}
variable "location" {
  type    = string
  default = "uksouth"
}
variable "prefix" {
  type    = string
  default = "zelab"
  validation {
    condition     = can(regex("^[a-z][a-z0-9]{2,13}$", var.prefix))
    error_message = "Use 3–14 lower-case alphanumeric characters starting with a letter."
  }
}
variable "network_cidr" {
  type    = string
  default = "10.42.0.0/16"
  validation {
    condition     = can(regex("^10\\.([1-9]?[0-9]|1[0-9]{2}|2[0-4][0-9]|25[0-5])\\.0\\.0/16$", var.network_cidr))
    error_message = "Supply a canonical private 10.x.0.0/16 network."
  }
}
variable "storage_enabled" {
  type    = bool
  default = false
}
variable "vm_enabled" {
  type    = bool
  default = false
}
variable "ssh_public_key" {
  type    = string
  default = ""
  validation {
    condition     = !var.vm_enabled || can(regex("^ssh-rsa [A-Za-z0-9+/]{340,}={0,2}( [^\\r\\n]+)?$", trimspace(var.ssh_public_key)))
    error_message = "For the VM supply a single OpenSSH RSA public key (2048 bits or stronger), never a private key."
  }
}

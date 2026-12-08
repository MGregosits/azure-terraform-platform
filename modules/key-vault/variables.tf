variable "name" {
  type = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}[a-z0-9]$", var.name))
    error_message = "The Key Vault name is 3-24 characters, starts with a letter, and only contains lowercase letters, numbers and dash."
  }
}

variable "location" {
  type = string

  validation {
    condition     = contains(["westus2"], var.location)
    error_message = "Location must be westus2."
  }
}

variable "resource_group_name" {
  type = string
}

variable "tenant_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "virtual_network_ids" {
  type = map(string)
}

variable "admin_object_id" {
  type = string
}

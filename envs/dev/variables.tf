variable "location" {
  type    = string
  default = "westus2"
}

variable "hub_cidr" {
  type = string
}

variable "spoke_cidr" {
  type = string
}

variable "key_vault_name" {
  type = string
}

variable "subnets" {
  type        = any
  description = "The contract is in the modules/network variable."
}

variable "key_vault_admin_object_id" {
  type = string
}

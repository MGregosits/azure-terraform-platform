variable "location" {
  type = string

  validation {
    condition     = contains(["westus2"], var.location)
    error_message = "Location must be westus2"
  }
}

variable "resource_group_name" {
  type = string
}

variable "hub_cidr" {
  type = string

  validation {
    condition     = can(cidrhost(var.hub_cidr, 0))
    error_message = "The hub_cidr is not a valid CIDR"
  }
}

variable "spoke_cidr" {
  type = string

  validation {
    condition     = can(cidrhost(var.spoke_cidr, 0))
    error_message = "The spoke_cidr is not a valid CIDR"
  }
}

variable "subnets" {
  type = map(object({
    vnet                              = string
    cidr                              = string
    delegation                        = optional(string)
    private_endpoint_network_policies = optional(string, "Disabled")
    nsg_rules = list(object({
      name                       = string
      priority                   = number
      direction                  = string
      access                     = string
      protocol                   = string
      source_address_prefix      = string
      source_port_range          = optional(string, "*")
      destination_port_range     = optional(string, "*")
      destination_address_prefix = optional(string, "*")
    }))
  }))

  validation {
    condition = alltrue([
      for subnet in var.subnets : contains(["hub", "spoke"], subnet.vnet)
    ])
    error_message = "The subnet vnet field must be either hub or spoke"
  }

  validation {
    condition = alltrue([
      for subnet in var.subnets : can(cidrhost(subnet.cidr, 0))
    ])
    error_message = "Every subnet CIDR has to be valid"
  }
}

variable "name" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "infrastructure_subnet_id" {
  type = string
}

variable "image" {
  type    = string
  default = "mcr.microsoft.com/k8se/quickstart:latest"
}

variable "probe_host" {
  type    = string
  default = null
}

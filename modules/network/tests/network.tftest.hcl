mock_provider "azurerm" {}

variables {
  location            = "westus2"
  resource_group_name = "rg-test"
  hub_cidr            = "10.0.0.0/16"
  spoke_cidr          = "10.1.0.0/16"

  subnets = {
    shared = {
      vnet = "hub"
      cidr = "10.0.0.0/24"
      nsg_rules = [
        {
          name                   = "allow-https-from-spoke"
          priority               = 100
          direction              = "Inbound"
          access                 = "Allow"
          protocol               = "Tcp"
          source_address_prefix  = "10.1.0.0/16"
          destination_port_range = "443"
        }
      ]
    }

    apps = {
      vnet       = "spoke"
      cidr       = "10.1.0.0/24"
      delegation = "Microsoft.App/environments"
      nsg_rules  = []
    }

    pe = {
      vnet                              = "spoke"
      cidr                              = "10.1.1.0/24"
      private_endpoint_network_policies = "Enabled"
      nsg_rules = [
        {
          name                   = "allow-https-from-spoke"
          priority               = 100
          direction              = "Inbound"
          access                 = "Allow"
          protocol               = "Tcp"
          source_address_prefix  = "10.1.0.0/16"
          destination_port_range = "443"
        }
      ]
    }
  }
}

run "accepts_the_lab_layout" {
  command = plan

  assert {
    condition     = azurerm_subnet.this["apps"].address_prefixes[0] == "10.1.0.0/24"
    error_message = "The apps subnet should stay on 10.1.0.0/24."
  }

  assert {
    condition     = azurerm_virtual_network_peering.this["hub-to-spoke"].allow_virtual_network_access
    error_message = "Hub to spoke peering should allow virtual network access."
  }
}

run "rejects_overlapping_subnets" {
  command = plan

  variables {
    subnets = {
      apps = {
        vnet       = "spoke"
        cidr       = "10.1.0.0/24"
        delegation = "Microsoft.App/environments"
        nsg_rules  = []
      }
      pe = {
        vnet                              = "spoke"
        cidr                              = "10.1.0.128/25"
        private_endpoint_network_policies = "Enabled"
        nsg_rules                         = []
      }
    }
  }

  expect_failures = [
    azurerm_subnet.this["apps"],
    azurerm_subnet.this["pe"],
  ]
}

run "rejects_overlapping_hub_and_spoke" {
  command = plan

  variables {
    spoke_cidr = "10.0.0.0/16"
  }

  expect_failures = [
    azurerm_virtual_network.this["hub"],
    azurerm_virtual_network.this["spoke"],
  ]
}

run "rejects_ssh_from_the_internet" {
  command = plan

  variables {
    subnets = {
      pe = {
        vnet = "spoke"
        cidr = "10.1.1.0/24"
        nsg_rules = [
          {
            name                   = "allow-ssh-from-anywhere"
            priority               = 100
            direction              = "Inbound"
            access                 = "Allow"
            protocol               = "Tcp"
            source_address_prefix  = "0.0.0.0/0"
            destination_port_range = "22"
          }
        ]
      }
    }
  }

  expect_failures = [
    azurerm_network_security_group.this["pe"],
  ]
}

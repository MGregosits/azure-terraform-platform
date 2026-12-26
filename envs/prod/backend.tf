terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "greg24"
    container_name       = "tfstate"
    key                  = "prod.terraform.tfstate"

    use_azuread_auth = true
    use_cli          = true
  }
}

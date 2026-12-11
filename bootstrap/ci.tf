variable "github_repository" {
  type    = string
  default = "MGregosits/azure-terraform-platform"
}

variable "github_oidc_repository" {
  type        = string
  default     = "MGregosits@100145203/azure-terraform-platform@1481223732"
  description = "Owner and repository in the OIDC sub claim, including the numeric IDs GitHub adds in the immutable subject format."
}

data "azurerm_subscription" "current" {}

locals {
  github_subjects = {
    plan  = "repo:${var.github_oidc_repository}:pull_request"
    apply = "repo:${var.github_oidc_repository}:environment:dev"
  }
}

resource "azurerm_user_assigned_identity" "github" {
  for_each = local.github_subjects

  name                = "id-github-${each.key}"
  location            = azurerm_resource_group.tfstate.location
  resource_group_name = azurerm_resource_group.tfstate.name
}

resource "azurerm_federated_identity_credential" "github" {
  for_each = local.github_subjects

  name                      = "github-${each.key}"
  user_assigned_identity_id = azurerm_user_assigned_identity.github[each.key].id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  subject                   = each.value
}

resource "azurerm_role_definition" "terraform_plan" {
  name  = "Terraform Plan Reader (${var.github_repository})"
  scope = data.azurerm_subscription.current.id

  permissions {
    actions = [
      "*/read",
      "Microsoft.OperationalInsights/workspaces/sharedKeys/action",
      "Microsoft.App/containerApps/listSecrets/action",
      "Microsoft.App/jobs/listSecrets/action",
    ]
  }

  assignable_scopes = [data.azurerm_subscription.current.id]
}

resource "azurerm_role_assignment" "github_plan" {
  scope              = data.azurerm_subscription.current.id
  role_definition_id = azurerm_role_definition.terraform_plan.role_definition_resource_id
  principal_id       = azurerm_user_assigned_identity.github["plan"].principal_id
  principal_type     = "ServicePrincipal"
}

resource "azurerm_role_assignment" "github_apply" {
  for_each = toset(["Contributor", "Role Based Access Control Administrator"])

  scope                = data.azurerm_subscription.current.id
  role_definition_name = each.value
  principal_id         = azurerm_user_assigned_identity.github["apply"].principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "github_state" {
  for_each = azurerm_user_assigned_identity.github

  scope                = azurerm_storage_container.tfstate.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = each.value.principal_id
  principal_type       = "ServicePrincipal"
}

output "tenant_id" {
  value = data.azurerm_client_config.current.tenant_id
}

output "subscription_id" {
  value = data.azurerm_client_config.current.subscription_id
}

output "github_client_ids" {
  value = { for key, identity in azurerm_user_assigned_identity.github : key => identity.client_id }
}

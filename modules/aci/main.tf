# Resource group to scope role assignment
data "azurerm_resource_group" "this" {
  name     = var.rg_name
}

# Azure AD application (represents the workload identity)
resource "azuread_application" "this" {
  display_name = var.app_name
}

# Service Principal for the app
resource "azuread_service_principal" "this" {
  application_id = azuread_application.app.application_id
  client_id = "??"
}

# Federated identity credential (trust GitHub Actions OIDC)
resource "azuread_application_federated_identity_credential" "github" {
  application_id = azuread_application.app.object_id
  display_name = "github-actions-federation"

  issuer    = "https://token.actions.githubusercontent.com"
  subject   = "repo:<YOUR_ORG>/<YOUR_REPO>:ref:refs/heads/main"
  audiences = ["api://AzureADTokenExchange"]
  
}

# Assign built-in Container Instance Contributor role at RG scope
resource "azurerm_role_assignment" "aci_contributor" {
  scope                = data.azurerm_resource_group.this.id
  role_definition_name = "Azure Container Instances Contributor Role"
  principal_id         = azuread_service_principal.sp.object_id
}
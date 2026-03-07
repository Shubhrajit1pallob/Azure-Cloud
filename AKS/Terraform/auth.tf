data "azuread_client_config" "current" {}


resource "azuread_application" "aks-ad" {
  display_name = "aks-application"
  owners       = [data.azuread_client_config.current.object_id]
}

resource "azuread_application_password" "aks" {
  application_id = azuread_application.aks-ad.id
  display_name   = "aks-terraform-secret"
}

resource "azuread_service_principal" "aks" {
  client_id = azuread_application.aks-ad.client_id
}

resource "azurerm_role_assignment" "aks-contributor" {
  scope = azurerm_resource_group.aks.id
  role_definition_name = "Contributor"
  principal_id = azuread_service_principal.aks.id
}
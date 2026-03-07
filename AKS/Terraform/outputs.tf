output "app-password" {
  value = azuread_application_password.aks.value
  sensitive = true
}
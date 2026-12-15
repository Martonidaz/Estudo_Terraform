output "grupo_de_recursos" {
  description = "Nome do grupo de recursos."
  value       = azurerm_resource_group.estudo.name
}

output "storage_account" {
  description = "Nome global da Storage Account."
  value       = azurerm_storage_account.dados.name
}

output "id" {
  description = "Resource ID of the Key Vault."
  value       = azurerm_key_vault.this.id
}

output "name" {
  description = "Name of the Key Vault."
  value       = azurerm_key_vault.this.name
}

output "vault_uri" {
  description = "URI of the Key Vault."
  value       = azurerm_key_vault.this.vault_uri
}

output "tenant_id" {
  description = "Tenant ID of the Key Vault."
  value       = azurerm_key_vault.this.tenant_id
}

output "tags" {
  description = "Tags applied to the Key Vault."
  value       = azurerm_key_vault.this.tags
}

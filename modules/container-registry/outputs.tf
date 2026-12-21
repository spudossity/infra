output "id" {
  description = "Resource ID of the container registry."
  value       = azurerm_container_registry.this.id
}

output "name" {
  description = "Name of the container registry."
  value       = azurerm_container_registry.this.name
}

output "login_server" {
  description = "Login server URL of the container registry."
  value       = azurerm_container_registry.this.login_server
}

output "tags" {
  description = "Tags applied to the container registry."
  value       = azurerm_container_registry.this.tags
}

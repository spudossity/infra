output "id" {
  description = "Resource ID of the ingress public IP."
  value       = azurerm_public_ip.ingress.id
}

output "name" {
  description = "Name of the ingress public IP."
  value       = azurerm_public_ip.ingress.name
}

output "resource_group_name" {
  description = "Resource group containing the ingress public IP."
  value       = azurerm_public_ip.ingress.resource_group_name
}

output "ip_address" {
  description = "Static IPv4 address of the ingress public IP."
  value       = azurerm_public_ip.ingress.ip_address
}

output "fqdn" {
  description = "Azure FQDN derived from the DNS label."
  value       = azurerm_public_ip.ingress.fqdn
}

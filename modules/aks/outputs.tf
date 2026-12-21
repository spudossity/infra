output "id" {
  description = "Resource ID of the AKS cluster."
  value       = azurerm_kubernetes_cluster.this.id
}

output "name" {
  description = "Name of the AKS cluster."
  value       = azurerm_kubernetes_cluster.this.name
}

output "oidc_issuer_url" {
  description = "OIDC issuer URL of the AKS cluster."
  value       = azurerm_kubernetes_cluster.this.oidc_issuer_url
}

output "kubelet_identity_object_id" {
  description = "Object ID of the kubelet managed identity."
  value       = join("", azurerm_kubernetes_cluster.this.kubelet_identity[*].object_id)
}

output "node_resource_group" {
  description = "Name of the AKS-managed node resource group."
  value       = azurerm_kubernetes_cluster.this.node_resource_group
}

output "tags" {
  description = "Tags applied to the AKS cluster."
  value       = azurerm_kubernetes_cluster.this.tags
}

output "outbound_ip_address" {
  description = "Static outbound IPv4 address of the AKS cluster."
  value       = azurerm_public_ip.outbound.ip_address
}

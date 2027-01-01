resource "azurerm_public_ip" "ingress" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = var.zones
  domain_name_label   = var.domain_name_label

  tags = merge(var.tags, {
    environment = var.environment
    managed_by  = "opentofu"
  })
}

data "azurerm_user_assigned_identity" "cluster" {
  name                = var.cluster_identity_name
  resource_group_name = var.cluster_identity_resource_group_name
}

resource "azurerm_role_assignment" "ingress_ip" {
  scope                            = azurerm_public_ip.ingress.id
  role_definition_name             = "Network Contributor"
  principal_id                     = data.azurerm_user_assigned_identity.cluster.principal_id
  skip_service_principal_aad_check = true
}

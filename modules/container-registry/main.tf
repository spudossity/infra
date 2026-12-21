resource "azurerm_container_registry" "this" {
  name                          = var.name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  sku                           = var.sku
  admin_enabled                 = var.admin_enabled
  anonymous_pull_enabled        = false
  public_network_access_enabled = var.public_network_access_enabled

  tags = merge(var.tags, {
    environment = var.environment
    managed_by  = "opentofu"
  })
}

resource "azurerm_role_assignment" "data_importer" {
  for_each = toset(var.data_importer_principal_ids)

  scope                            = azurerm_container_registry.this.id
  role_definition_name             = "Container Registry Data Importer and Data Reader"
  principal_id                     = each.value
  skip_service_principal_aad_check = true
}

resource "azurerm_resource_group" "this" {
  name     = var.name
  location = var.location
  tags = merge(var.tags, {
    environment = var.environment
    managed_by  = "opentofu"
  })
}

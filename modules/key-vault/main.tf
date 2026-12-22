data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "this" {
  name                          = var.name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = var.sku_name
  rbac_authorization_enabled    = true
  soft_delete_retention_days    = var.soft_delete_retention_days
  purge_protection_enabled      = var.purge_protection_enabled
  public_network_access_enabled = var.public_network_access_enabled

  # trivy:ignore:AVD-AZU-0013 Vault stays reachable from GitHub-hosted runners (OIDC deploys, secret seeding) and AKS egress, whose IPs are dynamic; private endpoints are not in place yet.
  network_acls {
    default_action = "Allow"
    bypass         = "AzureServices"
  }

  tags = merge(var.tags, {
    environment = var.environment
    managed_by  = "opentofu"
  })
}

resource "azurerm_role_assignment" "secrets_officer" {
  for_each = toset(var.secrets_officer_principal_ids)

  scope                            = azurerm_key_vault.this.id
  role_definition_name             = "Key Vault Secrets Officer"
  principal_id                     = each.value
  skip_service_principal_aad_check = true
}

resource "azurerm_role_assignment" "secrets_user" {
  for_each = toset(var.secrets_user_principal_ids)

  scope                            = azurerm_key_vault.this.id
  role_definition_name             = "Key Vault Secrets User"
  principal_id                     = each.value
  skip_service_principal_aad_check = true
}

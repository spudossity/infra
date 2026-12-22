mock_provider "azurerm" {
  mock_resource "azurerm_key_vault" {
    defaults = {
      id        = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-dev/providers/Microsoft.KeyVault/vaults/kv-spudossity-dev"
      vault_uri = "https://kv-spudossity-dev.vault.azure.net/"
    }
  }

  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id = "22222222-2222-2222-2222-222222222222"
    }
  }
}

variables {
  name                = "kv-spudossity-dev"
  resource_group_name = "rg-infra-dev"
  location            = "eastus2"
  environment         = "dev"
  tags = {
    project = "infra"
  }
}

run "defaults_are_safe" {
  command = plan

  assert {
    condition     = azurerm_key_vault.this.name == "kv-spudossity-dev"
    error_message = "Unexpected Key Vault name."
  }

  assert {
    condition     = azurerm_key_vault.this.sku_name == "standard"
    error_message = "SKU should default to standard."
  }

  assert {
    condition     = azurerm_key_vault.this.tenant_id == "22222222-2222-2222-2222-222222222222"
    error_message = "Tenant ID should come from the current client config."
  }

  assert {
    condition     = azurerm_key_vault.this.rbac_authorization_enabled == true
    error_message = "Key Vault should use Azure RBAC authorization."
  }

  assert {
    condition     = azurerm_key_vault.this.soft_delete_retention_days == 90
    error_message = "Soft-delete retention should default to 90 days."
  }

  assert {
    condition     = azurerm_key_vault.this.purge_protection_enabled == true
    error_message = "Purge protection should be enabled by default."
  }

  assert {
    condition     = azurerm_key_vault.this.public_network_access_enabled == true
    error_message = "Public network access should be enabled by default."
  }

  assert {
    condition     = one(azurerm_key_vault.this.network_acls).default_action == "Allow" && one(azurerm_key_vault.this.network_acls).bypass == "AzureServices"
    error_message = "Network ACLs should allow by default and bypass Azure services."
  }

  assert {
    condition = azurerm_key_vault.this.tags == tomap({
      project     = "infra"
      environment = "dev"
      managed_by  = "opentofu"
    })
    error_message = "Tags should merge caller tags with environment and managed_by."
  }

  assert {
    condition     = length(azurerm_role_assignment.secrets_officer) == 0 && length(azurerm_role_assignment.secrets_user) == 0
    error_message = "No role assignments should be created by default."
  }
}

run "dev_overrides" {
  command = plan

  variables {
    soft_delete_retention_days = 7
    purge_protection_enabled   = false
  }

  assert {
    condition     = azurerm_key_vault.this.soft_delete_retention_days == 7 && azurerm_key_vault.this.purge_protection_enabled == false
    error_message = "dev overrides should shorten soft-delete retention and disable purge protection."
  }
}

run "shared_environment" {
  command = plan

  variables {
    name                = "kv-spudossity-shared"
    resource_group_name = "rg-infra-shared"
    environment         = "shared"
  }

  assert {
    condition     = azurerm_key_vault.this.tags["environment"] == "shared"
    error_message = "shared should be an accepted environment."
  }
}

run "premium_private_sku" {
  command = plan

  variables {
    sku_name                      = "premium"
    public_network_access_enabled = false
  }

  assert {
    condition     = azurerm_key_vault.this.sku_name == "premium" && azurerm_key_vault.this.public_network_access_enabled == false
    error_message = "SKU and public network access should be configurable."
  }
}

run "role_assignments" {
  command = plan

  variables {
    secrets_officer_principal_ids = ["6990a653-9076-43b3-8165-58ef599231b1"]
    secrets_user_principal_ids = [
      "33333333-3333-3333-3333-333333333333",
      "44444444-4444-4444-4444-444444444444",
    ]
  }

  assert {
    condition     = toset(keys(azurerm_role_assignment.secrets_officer)) == toset(["6990a653-9076-43b3-8165-58ef599231b1"])
    error_message = "Secrets Officer assignments should be keyed by principal ID."
  }

  assert {
    condition     = toset(keys(azurerm_role_assignment.secrets_user)) == toset(var.secrets_user_principal_ids)
    error_message = "Secrets User assignments should be keyed by principal ID."
  }

  assert {
    condition = alltrue([
      for id, ra in azurerm_role_assignment.secrets_officer :
      ra.role_definition_name == "Key Vault Secrets Officer" && ra.principal_id == id && ra.scope == azurerm_key_vault.this.id
    ])
    error_message = "Each officer assignment should grant Key Vault Secrets Officer on the vault."
  }

  assert {
    condition = alltrue([
      for id, ra in azurerm_role_assignment.secrets_user :
      ra.role_definition_name == "Key Vault Secrets User" && ra.principal_id == id && ra.scope == azurerm_key_vault.this.id
    ])
    error_message = "Each user assignment should grant Key Vault Secrets User on the vault."
  }

  assert {
    condition = alltrue([
      for ra in concat(values(azurerm_role_assignment.secrets_officer), values(azurerm_role_assignment.secrets_user)) :
      coalesce(ra.skip_service_principal_aad_check, false) == false
    ])
    error_message = "Role assignments must not force principalType to ServicePrincipal; officer principals can be Users."
  }
}

run "rejects_short_name" {
  command = plan
  variables { name = "kv" }
  expect_failures = [var.name]
}

run "rejects_long_name" {
  command = plan
  variables { name = "kv-spudossity-toolongname" }
  expect_failures = [var.name]
}

run "rejects_name_starting_with_digit" {
  command = plan
  variables { name = "1v-spudossity-dev" }
  expect_failures = [var.name]
}

run "rejects_name_ending_with_hyphen" {
  command = plan
  variables { name = "kv-spudossity-dev-" }
  expect_failures = [var.name]
}

run "rejects_name_with_consecutive_hyphens" {
  command = plan
  variables { name = "kv--spudossity-dev" }
  expect_failures = [var.name]
}

run "rejects_uppercase_name" {
  command = plan
  variables { name = "kv-Spudossity-dev" }
  expect_failures = [var.name]
}

run "rejects_invalid_sku" {
  command = plan
  variables { sku_name = "basic" }
  expect_failures = [var.sku_name]
}

run "rejects_invalid_environment" {
  command = plan
  variables { environment = "sandbox" }
  expect_failures = [var.environment]
}

run "rejects_short_soft_delete_retention" {
  command = plan
  variables { soft_delete_retention_days = 6 }
  expect_failures = [var.soft_delete_retention_days]
}

run "rejects_long_soft_delete_retention" {
  command = plan
  variables { soft_delete_retention_days = 91 }
  expect_failures = [var.soft_delete_retention_days]
}

run "rejects_fractional_soft_delete_retention" {
  command = plan
  variables { soft_delete_retention_days = 7.5 }
  expect_failures = [var.soft_delete_retention_days]
}

run "rejects_non_uuid_secrets_officer_principal_id" {
  command = plan
  variables { secrets_officer_principal_ids = ["not-a-uuid"] }
  expect_failures = [var.secrets_officer_principal_ids]
}

run "rejects_non_uuid_secrets_user_principal_id" {
  command = plan
  variables { secrets_user_principal_ids = ["not-a-uuid"] }
  expect_failures = [var.secrets_user_principal_ids]
}

run "rejects_blank_resource_group_name" {
  command = plan
  variables { resource_group_name = "  " }
  expect_failures = [var.resource_group_name]
}

run "rejects_blank_location" {
  command = plan
  variables { location = "  " }
  expect_failures = [var.location]
}

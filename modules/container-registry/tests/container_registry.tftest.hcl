mock_provider "azurerm" {
  mock_resource "azurerm_container_registry" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-dev/providers/Microsoft.ContainerRegistry/registries/crspudossitydev"
    }
  }
}

variables {
  name                = "crspudossitydev"
  resource_group_name = "rg-infra-dev"
  location            = "eastus2"
  environment         = "dev"
  tags = {
    project = "infra"
  }
}

run "valid_dev_input" {
  command = plan

  assert {
    condition     = azurerm_container_registry.this.name == "crspudossitydev"
    error_message = "Unexpected registry name."
  }

  assert {
    condition     = azurerm_container_registry.this.sku == "Basic"
    error_message = "SKU should default to Basic."
  }

  assert {
    condition     = azurerm_container_registry.this.admin_enabled == false
    error_message = "Admin user should be disabled by default."
  }

  assert {
    condition     = azurerm_container_registry.this.anonymous_pull_enabled == false
    error_message = "Anonymous pull should be disabled."
  }

  assert {
    condition     = azurerm_container_registry.this.public_network_access_enabled == true
    error_message = "Public network access should be enabled by default."
  }

  assert {
    condition = azurerm_container_registry.this.tags == tomap({
      project     = "infra"
      environment = "dev"
      managed_by  = "opentofu"
    })
    error_message = "Tags should merge caller tags with environment and managed_by."
  }
}

run "valid_shared_environment" {
  command = plan

  variables {
    name                = "crspudossity"
    resource_group_name = "rg-infra-shared"
    environment         = "shared"
  }

  assert {
    condition     = azurerm_container_registry.this.name == "crspudossity"
    error_message = "Unexpected registry name."
  }

  assert {
    condition     = azurerm_container_registry.this.sku == "Basic"
    error_message = "SKU should default to Basic."
  }

  assert {
    condition     = azurerm_container_registry.this.tags["environment"] == "shared"
    error_message = "shared should be an accepted environment."
  }
}

run "valid_staging_standard_sku" {
  command = plan

  variables {
    name        = "crspudossitystaging"
    environment = "staging"
    sku         = "Standard"
  }

  assert {
    condition     = azurerm_container_registry.this.sku == "Standard"
    error_message = "Explicit Standard SKU should be applied."
  }
}

run "valid_prod_premium_sku" {
  command = plan

  variables {
    name                          = "crspudossityprod"
    environment                   = "prod"
    sku                           = "Premium"
    public_network_access_enabled = false
  }

  assert {
    condition     = azurerm_container_registry.this.sku == "Premium"
    error_message = "Explicit Premium SKU should be applied."
  }

  assert {
    condition     = azurerm_container_registry.this.public_network_access_enabled == false
    error_message = "Public network access should be configurable."
  }
}

run "no_data_importer_by_default" {
  command = plan

  assert {
    condition     = length(azurerm_role_assignment.data_importer) == 0
    error_message = "No data importer role assignments should be created by default."
  }
}

run "data_importer_role_assignments" {
  command = plan

  variables {
    data_importer_principal_ids = [
      "6da55fee-1abe-4822-9bcf-49de0a04d251",
      "22222222-2222-2222-2222-222222222222",
    ]
  }

  assert {
    condition     = length(azurerm_role_assignment.data_importer) == 2
    error_message = "One data importer role assignment should be created per principal."
  }

  assert {
    condition     = toset(keys(azurerm_role_assignment.data_importer)) == toset(var.data_importer_principal_ids)
    error_message = "Role assignments should be keyed by principal ID."
  }

  assert {
    condition = alltrue([
      for id, ra in azurerm_role_assignment.data_importer :
      ra.role_definition_name == "Container Registry Data Importer and Data Reader" &&
      ra.principal_id == id &&
      ra.scope == azurerm_container_registry.this.id
    ])
    error_message = "Each assignment should grant Container Registry Data Importer and Data Reader to its principal on the registry."
  }
}

run "rejects_non_uuid_data_importer_principal_id" {
  command = plan

  variables {
    data_importer_principal_ids = ["not-a-uuid"]
  }

  expect_failures = [var.data_importer_principal_ids]
}

run "rejects_short_name" {
  command = plan

  variables {
    name = "crsp"
  }

  expect_failures = [var.name]
}

run "rejects_name_with_hyphen" {
  command = plan

  variables {
    name = "cr-spudossity-dev"
  }

  expect_failures = [var.name]
}

run "rejects_uppercase_name" {
  command = plan

  variables {
    name = "crSpudossityDev"
  }

  expect_failures = [var.name]
}

run "rejects_invalid_sku" {
  command = plan

  variables {
    sku = "Free"
  }

  expect_failures = [var.sku]
}

run "rejects_invalid_environment" {
  command = plan

  variables {
    environment = "sandbox"
  }

  expect_failures = [var.environment]
}

run "rejects_blank_resource_group_name" {
  command = plan

  variables {
    resource_group_name = "  "
  }

  expect_failures = [var.resource_group_name]
}

run "rejects_blank_location" {
  command = plan

  variables {
    location = "  "
  }

  expect_failures = [var.location]
}

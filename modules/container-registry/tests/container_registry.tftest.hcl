mock_provider "azurerm" {}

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

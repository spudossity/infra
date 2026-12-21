mock_provider "azurerm" {}

variables {
  name        = "rg-infra-dev"
  location    = "eastus2"
  environment = "dev"
  tags = {
    team = "platform"
  }
}

run "valid_dev_input" {
  command = plan

  assert {
    condition     = azurerm_resource_group.this.name == "rg-infra-dev"
    error_message = "Unexpected resource group name."
  }

  assert {
    condition     = azurerm_resource_group.this.location == "eastus2"
    error_message = "Unexpected location."
  }

  assert {
    condition = azurerm_resource_group.this.tags == tomap({
      team        = "platform"
      environment = "dev"
      managed_by  = "opentofu"
    })
    error_message = "Tags should merge caller tags with environment and managed_by."
  }
}

run "valid_shared_environment" {
  command = plan

  variables {
    name        = "rg-infra-shared"
    environment = "shared"
  }

  assert {
    condition     = azurerm_resource_group.this.name == "rg-infra-shared"
    error_message = "Unexpected resource group name."
  }

  assert {
    condition     = azurerm_resource_group.this.tags["environment"] == "shared"
    error_message = "shared should be an accepted environment."
  }
}

run "valid_staging_environment" {
  command = plan

  variables {
    environment = "staging"
  }

  assert {
    condition     = azurerm_resource_group.this.tags["environment"] == "staging"
    error_message = "staging should be an accepted environment."
  }
}

run "valid_prod_environment" {
  command = plan

  variables {
    environment = "prod"
  }

  assert {
    condition     = azurerm_resource_group.this.tags["environment"] == "prod"
    error_message = "prod should be an accepted environment."
  }
}

run "rejects_invalid_environment" {
  command = plan

  variables {
    environment = "sandbox"
  }

  expect_failures = [var.environment]
}

run "rejects_name_ending_with_period" {
  command = plan

  variables {
    name = "rg-infra-dev."
  }

  expect_failures = [var.name]
}

run "rejects_name_with_invalid_chars" {
  command = plan

  variables {
    name = "rg infra/dev"
  }

  expect_failures = [var.name]
}

run "rejects_blank_location" {
  command = plan

  variables {
    location = "  "
  }

  expect_failures = [var.location]
}

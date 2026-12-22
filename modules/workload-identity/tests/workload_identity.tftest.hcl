mock_provider "azurerm" {
  mock_resource "azurerm_user_assigned_identity" {
    defaults = {
      id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-dev/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-eso-dev"
      client_id    = "55555555-5555-5555-5555-555555555555"
      principal_id = "11111111-1111-1111-1111-111111111111"
      tenant_id    = "22222222-2222-2222-2222-222222222222"
    }
  }
}

variables {
  name                      = "id-eso-dev"
  resource_group_name       = "rg-infra-dev"
  location                  = "eastus2"
  environment               = "dev"
  oidc_issuer_url           = "https://eastus2.oic.prod-aks.azure.com/tenant/cluster/"
  service_account_namespace = "external-secrets"
  service_account_name      = "eso-dev"
  tags = {
    project = "infra"
  }
}

run "binds_service_account_subject" {
  command = plan

  assert {
    condition     = azurerm_user_assigned_identity.this.name == "id-eso-dev"
    error_message = "Unexpected managed identity name."
  }

  assert {
    condition = azurerm_user_assigned_identity.this.tags == tomap({
      project     = "infra"
      environment = "dev"
      managed_by  = "opentofu"
    })
    error_message = "Tags should merge caller tags with environment and managed_by."
  }

  assert {
    condition     = azurerm_federated_identity_credential.this.name == "aks-workload-identity"
    error_message = "Federated credential name should default to aks-workload-identity."
  }

  assert {
    condition     = azurerm_federated_identity_credential.this.audience == tolist(["api://AzureADTokenExchange"])
    error_message = "Federated credential audience should be api://AzureADTokenExchange."
  }

  assert {
    condition     = azurerm_federated_identity_credential.this.issuer == var.oidc_issuer_url
    error_message = "Federated credential issuer should be the AKS OIDC issuer URL."
  }

  assert {
    condition     = azurerm_federated_identity_credential.this.subject == "system:serviceaccount:external-secrets:eso-dev"
    error_message = "Federated credential subject should be system:serviceaccount:<namespace>:<name>."
  }

  assert {
    condition     = length(azurerm_role_assignment.this) == 0
    error_message = "No role assignments should be created by default."
  }
}

run "role_assignments_keyed_by_static_key" {
  command = plan

  variables {
    role_assignments = {
      env_key_vault = {
        scope                = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-dev/providers/Microsoft.KeyVault/vaults/kv-spudossity-dev"
        role_definition_name = "Key Vault Secrets User"
      }
    }
  }

  assert {
    condition     = toset(keys(azurerm_role_assignment.this)) == toset(["env_key_vault"])
    error_message = "Role assignments should be keyed by the static map key."
  }

  assert {
    condition = alltrue([
      for k, ra in azurerm_role_assignment.this :
      ra.scope == var.role_assignments[k].scope &&
      ra.role_definition_name == "Key Vault Secrets User" &&
      ra.principal_id == azurerm_user_assigned_identity.this.principal_id &&
      ra.skip_service_principal_aad_check == true
    ])
    error_message = "Each role assignment should grant the configured role on the configured scope to the managed identity."
  }
}

run "rejects_non_https_oidc_issuer_url" {
  command = plan
  variables { oidc_issuer_url = "http://issuer.example.com/" }
  expect_failures = [var.oidc_issuer_url]
}

run "rejects_invalid_service_account_namespace" {
  command = plan
  variables { service_account_namespace = "External_Secrets" }
  expect_failures = [var.service_account_namespace]
}

run "rejects_invalid_service_account_name" {
  command = plan
  variables { service_account_name = "-eso-dev" }
  expect_failures = [var.service_account_name]
}

run "rejects_invalid_environment" {
  command = plan
  variables { environment = "sandbox" }
  expect_failures = [var.environment]
}

run "rejects_blank_name" {
  command = plan
  variables { name = "  " }
  expect_failures = [var.name]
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

run "binds_explicit_federated_subject" {
  command = plan

  variables {
    name                      = "id-agent-framework-dev"
    oidc_issuer_url           = "https://token.actions.githubusercontent.com"
    federated_subject         = "repo:spudossity/agent-framework:environment:dev"
    federated_credential_name = "github-actions-agent-framework-dev"
    service_account_namespace = null
    service_account_name      = null
    role_assignments = {
      container_registry = {
        scope                = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-shared/providers/Microsoft.ContainerRegistry/registries/crspudossity"
        role_definition_name = "AcrPush"
      }
    }
  }

  assert {
    condition     = azurerm_federated_identity_credential.this.subject == "repo:spudossity/agent-framework:environment:dev"
    error_message = "Federated credential subject should be the explicit federated_subject."
  }

  assert {
    condition     = azurerm_federated_identity_credential.this.issuer == "https://token.actions.githubusercontent.com"
    error_message = "Federated credential issuer should be the GitHub Actions OIDC issuer."
  }

  assert {
    condition     = azurerm_federated_identity_credential.this.audience == tolist(["api://AzureADTokenExchange"])
    error_message = "Federated credential audience should be api://AzureADTokenExchange."
  }

  assert {
    condition = (
      length(azurerm_role_assignment.this) == 1 &&
      azurerm_role_assignment.this["container_registry"].role_definition_name == "AcrPush" &&
      endswith(azurerm_role_assignment.this["container_registry"].scope, "/registries/crspudossity")
    )
    error_message = "Only AcrPush on crspudossity should be granted."
  }
}

run "rejects_missing_subject_and_service_account" {
  command = plan
  variables {
    service_account_namespace = null
    service_account_name      = null
  }
  expect_failures = [var.federated_subject]
}

run "rejects_subject_combined_with_service_account" {
  command = plan
  variables {
    federated_subject = "repo:spudossity/agent-framework:environment:dev"
  }
  expect_failures = [var.federated_subject]
}

run "rejects_blank_federated_subject" {
  command = plan
  variables {
    federated_subject         = "  "
    service_account_namespace = null
    service_account_name      = null
  }
  expect_failures = [var.federated_subject]
}

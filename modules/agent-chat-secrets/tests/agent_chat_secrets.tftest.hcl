mock_provider "azurerm" {}

mock_provider "random" {
  mock_resource "random_password" {
    defaults = {
      result = "MockPassword1234!MockPassword123"
    }
  }

  mock_resource "random_id" {
    defaults = {
      hex = "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
    }
  }
}

variables {
  key_vault_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-dev/providers/Microsoft.KeyVault/vaults/kv-spudossity-dev"
  environment  = "dev"
  tags = {
    project = "infra"
  }
}

run "creates_four_secrets_in_the_vault" {
  command = apply

  assert {
    condition = toset(keys(azurerm_key_vault_secret.this)) == toset([
      "agent-chat-webui-admin-password",
      "agent-chat-webui-qa-password",
      "agent-chat-webui-secret-key",
      "agent-chat-api-key",
    ])
    error_message = "Exactly the four agent-chat secrets should be created."
  }

  assert {
    condition = alltrue([
      for name, secret in azurerm_key_vault_secret.this :
      secret.name == name &&
      secret.key_vault_id == var.key_vault_id &&
      secret.content_type == "text/plain; charset=utf-8"
    ])
    error_message = "Every secret should be stored in the given vault with a content type."
  }

  assert {
    condition = alltrue([
      for name, secret in azurerm_key_vault_secret.this :
      secret.tags == tomap({
        project     = "infra"
        environment = "dev"
        managed_by  = "opentofu"
        app         = "agent-chat"
      })
    ])
    error_message = "Secret tags should contain only the expected metadata."
  }

  assert {
    condition = (
      nonsensitive(azurerm_key_vault_secret.this["agent-chat-webui-admin-password"].value == random_password.password["agent-chat-webui-admin-password"].result) &&
      nonsensitive(azurerm_key_vault_secret.this["agent-chat-webui-qa-password"].value == random_password.password["agent-chat-webui-qa-password"].result) &&
      nonsensitive(azurerm_key_vault_secret.this["agent-chat-webui-secret-key"].value == random_id.key["agent-chat-webui-secret-key"].hex) &&
      nonsensitive(azurerm_key_vault_secret.this["agent-chat-api-key"].value == random_id.key["agent-chat-api-key"].hex)
    )
    error_message = "Each secret should store its generated value."
  }
}

run "generates_strong_passwords_and_hex_keys" {
  command = plan

  assert {
    condition = toset(keys(random_password.password)) == toset([
      "agent-chat-webui-admin-password",
      "agent-chat-webui-qa-password",
    ])
    error_message = "Generate separate admin and QA passwords."
  }

  assert {
    condition = alltrue([
      for name, password in random_password.password :
      password.length >= 24 &&
      password.special &&
      password.min_upper >= 1 &&
      password.min_lower >= 1 &&
      password.min_numeric >= 1 &&
      password.min_special >= 1 &&
      password.override_special == "!#%*-_=+."
    ])
    error_message = "Passwords must be at least 24 characters with upper, lower, numeric and safe special characters."
  }

  assert {
    condition = (
      toset(keys(random_id.key)) == toset(["agent-chat-webui-secret-key", "agent-chat-api-key"]) &&
      alltrue([for name, key in random_id.key : key.byte_length == 32])
    )
    error_message = "Both keys must be 32 random bytes."
  }
}

run "rejects_invalid_vault_id" {
  command = plan

  variables {
    key_vault_id = "kv-spudossity-dev"
  }

  expect_failures = [var.key_vault_id]
}

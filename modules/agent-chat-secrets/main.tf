resource "random_password" "password" {
  for_each = toset([
    "agent-chat-webui-admin-password",
    "agent-chat-webui-qa-password",
  ])

  length           = 32
  special          = true
  override_special = "!#%*-_=+."
  min_upper        = 1
  min_lower        = 1
  min_numeric      = 1
  min_special      = 1
}

resource "random_id" "key" {
  for_each = toset([
    "agent-chat-webui-secret-key",
    "agent-chat-api-key",
  ])

  byte_length = 32
}

locals {
  secrets = merge(
    {
      for name, password in random_password.password : name => {
        value        = password.result
        content_type = "text/plain; charset=utf-8"
      }
    },
    {
      for name, key in random_id.key : name => {
        value        = key.hex
        content_type = "text/plain; charset=utf-8"
      }
    }
  )

  secret_names = toset([
    "agent-chat-webui-admin-password",
    "agent-chat-webui-qa-password",
    "agent-chat-webui-secret-key",
    "agent-chat-api-key",
  ])
}

resource "azurerm_key_vault_secret" "this" {
  for_each = local.secret_names

  name         = each.key
  key_vault_id = var.key_vault_id
  value        = local.secrets[each.key].value
  content_type = local.secrets[each.key].content_type

  tags = merge(var.tags, {
    environment = var.environment
    managed_by  = "opentofu"
    app         = "agent-chat"
  })

  lifecycle {
    ignore_changes = [value]
  }
}

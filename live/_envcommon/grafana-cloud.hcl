locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl"))
}

# The stack URL is a plain input; the token comes from Key Vault via a data source in the module. No secret is stored in git.
generate "grafana_provider" {
  path      = "provider_grafana.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "grafana" {
  url  = var.grafana_cloud_url
  auth = data.azurerm_key_vault_secret.grafana_cloud_sa_token.value
}
EOF
}

terraform {
  source = "${get_repo_root()}/modules//grafana-alerting"
}

dependency "key_vault" {
  config_path = "../key-vault"

  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-${local.env.locals.environment}/providers/Microsoft.KeyVault/vaults/kv-spudossity-${local.env.locals.environment}"
  }
}

dependency "shared_key_vault" {
  config_path = "../../shared/key-vault"

  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-shared/providers/Microsoft.KeyVault/vaults/kv-spudossity-shared"
  }
}

inputs = {
  grafana_cloud_url   = "https://spudoss.grafana.net"
  dev_key_vault_id    = dependency.key_vault.outputs.id
  shared_key_vault_id = dependency.shared_key_vault.outputs.id
}

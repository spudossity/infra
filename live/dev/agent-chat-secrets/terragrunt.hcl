include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl"))
}

terraform {
  source = "${get_repo_root()}/modules/agent-chat-secrets"
}

dependency "key_vault" {
  config_path = "../key-vault"

  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-${local.env.locals.environment}/providers/Microsoft.KeyVault/vaults/kv-spudossity-${local.env.locals.environment}"
  }
}

inputs = {
  key_vault_id = dependency.key_vault.outputs.id
  environment  = local.env.locals.environment
  tags         = local.env.locals.default_tags
}

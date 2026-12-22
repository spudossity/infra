locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  optional_inputs = {
    soft_delete_retention_days    = try(local.env.locals.key_vault_soft_delete_retention_days, null)
    purge_protection_enabled      = try(local.env.locals.key_vault_purge_protection_enabled, null)
    secrets_officer_principal_ids = try(local.env.locals.key_vault_secrets_officer_principal_ids, null)
    secrets_user_principal_ids    = try(local.env.locals.key_vault_secrets_user_principal_ids, null)
  }
}

terraform {
  source = "${get_repo_root()}/modules/key-vault"
}

dependency "resource_group" {
  config_path = "../resource-group"

  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs = {
    name     = "rg-infra-${local.env.locals.environment}"
    location = local.env.locals.location
  }
}

inputs = merge(
  {
    name                = "kv-spudossity-${local.env.locals.environment}"
    resource_group_name = dependency.resource_group.outputs.name
    location            = dependency.resource_group.outputs.location
    environment         = local.env.locals.environment
    tags                = local.env.locals.default_tags
  },
  { for k, v in local.optional_inputs : k => v if v != null },
)

locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl"))
}

terraform {
  source = "${get_repo_root()}/modules/workload-identity"
}

dependency "resource_group" {
  config_path = "../resource-group"

  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs = {
    name     = "rg-infra-${local.env.locals.environment}"
    location = local.env.locals.location
  }
}

dependency "aks" {
  config_path = "../aks"

  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs = {
    oidc_issuer_url = "https://eastus2.oic.prod-aks.azure.com/00000000-0000-0000-0000-000000000000/11111111-1111-1111-1111-111111111111/"
  }
}

dependency "env_key_vault" {
  config_path = "../key-vault"

  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-${local.env.locals.environment}/providers/Microsoft.KeyVault/vaults/kv-spudossity-${local.env.locals.environment}"
  }
}

inputs = {
  name                      = "id-eso-${local.env.locals.environment}"
  resource_group_name       = dependency.resource_group.outputs.name
  location                  = dependency.resource_group.outputs.location
  environment               = local.env.locals.environment
  oidc_issuer_url           = dependency.aks.outputs.oidc_issuer_url
  service_account_namespace = "external-secrets"
  service_account_name      = "eso-${local.env.locals.environment}"
  tags                      = local.env.locals.default_tags

  role_assignments = {
    env_key_vault = {
      scope                = dependency.env_key_vault.outputs.id
      role_definition_name = "Key Vault Secrets User"
    }
  }
}

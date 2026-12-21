include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl"))
}

terraform {
  source = "${get_repo_root()}/modules/container-registry"
}

dependency "resource_group" {
  config_path = "../resource-group"

  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs = {
    name     = "rg-infra-shared"
    location = local.env.locals.location
  }
}

inputs = {
  name                = "crspudossity"
  resource_group_name = dependency.resource_group.outputs.name
  location            = dependency.resource_group.outputs.location
  environment         = local.env.locals.environment
  sku                 = local.env.locals.acr_sku
  admin_enabled       = false

  data_importer_principal_ids = ["6da55fee-1abe-4822-9bcf-49de0a04d251"]
  tags                        = local.env.locals.default_tags
}

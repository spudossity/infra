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
    name     = "rg-infra-${local.env.locals.environment}"
    location = local.env.locals.location
  }
}

inputs = {
  name                = "crspudossity${local.env.locals.environment}"
  resource_group_name = dependency.resource_group.outputs.name
  location            = dependency.resource_group.outputs.location
  environment         = local.env.locals.environment
  sku                 = try(local.env.locals.acr_sku, "Basic")
  tags                = local.env.locals.default_tags
}

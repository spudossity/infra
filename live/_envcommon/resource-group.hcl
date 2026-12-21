locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl"))
}

terraform {
  source = "${get_repo_root()}/modules/resource-group"
}

inputs = {
  name        = "rg-infra-${local.env.locals.environment}"
  location    = local.env.locals.location
  environment = local.env.locals.environment
  tags        = local.env.locals.default_tags
}

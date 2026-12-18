include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl"))
}

terraform {
  source = "../../../modules/resource-group"
}

inputs = {
  name        = "rg-infra-dev"
  location    = local.env.locals.location
  environment = local.env.locals.environment
  tags        = local.env.locals.default_tags
}

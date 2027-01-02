include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl"))
}

# Second static public IP for the agents gateway (agent chat design). Reuses the
# ingress-ip module; the name and DNS label are fixed by the design:
#   pip-aks-infra-dev-agents / spudossity-aks-eastus2-01-agents.eastus2.cloudapp.azure.com
terraform {
  source = "${get_repo_root()}/modules/ingress-ip"
}

dependency "resource_group" {
  config_path = "../resource-group"

  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs = {
    name     = "rg-infra-${local.env.locals.environment}"
    location = local.env.locals.location
  }
}

# Ordering dependency: the module reads the cluster identity (id-<cluster name>) with a
# data source, so the aks unit must be applied first. modules/aks does not output the
# identity; its name is derived there as "id-${name}".
dependency "aks" {
  config_path = "../aks"

  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs = {
    name = "aks-infra-${local.env.locals.environment}"
  }
}

inputs = {
  name                                 = "pip-aks-infra-${local.env.locals.environment}-agents"
  resource_group_name                  = dependency.resource_group.outputs.name
  location                             = dependency.resource_group.outputs.location
  environment                          = local.env.locals.environment
  domain_name_label                    = "spudossity-aks-eastus2-01-agents"
  cluster_identity_name                = "id-${dependency.aks.outputs.name}"
  cluster_identity_resource_group_name = dependency.resource_group.outputs.name
  tags                                 = local.env.locals.default_tags
}

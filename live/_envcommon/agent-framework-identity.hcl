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

dependency "container_registry" {
  config_path = "../../shared/container-registry"

  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-shared/providers/Microsoft.ContainerRegistry/registries/crspudossity"
  }
}

inputs = {
  name                      = "id-agent-framework-${local.env.locals.environment}"
  resource_group_name       = dependency.resource_group.outputs.name
  location                  = dependency.resource_group.outputs.location
  environment               = local.env.locals.environment
  oidc_issuer_url           = "https://token.actions.githubusercontent.com"
  federated_subject         = "repo:spudossity@370419483/agent-framework@1507085864:environment:${local.env.locals.environment}"
  federated_credential_name = "github-actions-agent-framework-${local.env.locals.environment}"
  tags                      = local.env.locals.default_tags

  role_assignments = {
    container_registry = {
      scope                = dependency.container_registry.outputs.id
      role_definition_name = "AcrPush"
    }
  }
}

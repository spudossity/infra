locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  optional_inputs = {
    node_vm_size      = try(local.env.locals.aks_vm_size, null)
    node_count        = try(local.env.locals.aks_node_count, null)
    os_disk_size_gb   = try(local.env.locals.aks_os_disk_size_gb, null)
    max_pods          = try(local.env.locals.aks_max_pods, null)
    outbound_ip_zones = try(local.env.locals.aks_outbound_ip_zones, null)
  }
}

terraform {
  source = "${get_repo_root()}/modules/aks"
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

inputs = merge(
  {
    name                = "aks-infra-${local.env.locals.environment}"
    dns_prefix          = "aks-infra-${local.env.locals.environment}"
    resource_group_name = dependency.resource_group.outputs.name
    location            = dependency.resource_group.outputs.location
    environment         = local.env.locals.environment
    acr_id              = dependency.container_registry.outputs.id
    tags                = local.env.locals.default_tags

    rbac_cluster_admin_principal_ids = local.env.locals.aks_rbac_cluster_admin_principal_ids
  },
  { for k, v in local.optional_inputs : k => v if v != null },
)

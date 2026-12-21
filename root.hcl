generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "azurerm" {
  features {}
  use_oidc = true
}
EOF
}

locals {
  env_file    = find_in_parent_folders("env.hcl", "")
  env_configs = [for f in compact([local.env_file]) : read_terragrunt_config(f).locals]
}

remote_state {
  backend = "azurerm"

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = {
    resource_group_name  = length(local.env_configs) > 0 ? local.env_configs[0].state_resource_group : get_env("TF_STATE_RESOURCE_GROUP", "")
    storage_account_name = length(local.env_configs) > 0 ? local.env_configs[0].state_storage_account : get_env("TF_STATE_STORAGE_ACCOUNT", "")
    container_name       = length(local.env_configs) > 0 ? try(local.env_configs[0].state_container, "tfstate") : get_env("TF_STATE_CONTAINER", "tfstate")
    key                  = "${path_relative_to_include()}/tofu.tfstate"
    use_oidc             = true
  }
}

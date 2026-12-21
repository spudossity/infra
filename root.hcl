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
  env_file   = find_in_parent_folders("env.hcl", "")
  env_locals = try(read_terragrunt_config(local.env_file).locals, {})
}

remote_state {
  backend = "azurerm"

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = {
    resource_group_name  = try(local.env_locals.state_resource_group, get_env("TF_STATE_RESOURCE_GROUP", ""))
    storage_account_name = try(local.env_locals.state_storage_account, get_env("TF_STATE_STORAGE_ACCOUNT", ""))
    container_name       = try(local.env_locals.state_container, get_env("TF_STATE_CONTAINER", "tfstate"))
    key                  = "${path_relative_to_include()}/tofu.tfstate"
    use_oidc             = true
  }
}

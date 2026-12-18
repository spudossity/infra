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

remote_state {
  backend = "azurerm"

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = {
    resource_group_name  = get_env("TF_STATE_RESOURCE_GROUP", "")
    storage_account_name = get_env("TF_STATE_STORAGE_ACCOUNT", "")
    container_name       = get_env("TF_STATE_CONTAINER", "tfstate")
    key                  = "${path_relative_to_include()}/tofu.tfstate"
    use_oidc             = true
  }
}

locals {
  environment           = "dev"
  location              = "eastus2"
  state_resource_group  = "rg-tfstate-dev"
  state_storage_account = "stspudossitytfstatedev"
  state_container       = "tfstate"
  default_tags = {
    project = "infra"
  }
}

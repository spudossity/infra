locals {
  environment           = "shared"
  location              = "eastus2"
  acr_sku               = "Basic"
  state_resource_group  = "rg-tfstate-shared"
  state_storage_account = "stspudossitytfshared"
  state_container       = "tfstate"
  default_tags = {
    project = "infra"
  }
}

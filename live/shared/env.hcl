locals {
  environment                             = "shared"
  location                                = "eastus2"
  acr_sku                                 = "Basic"
  key_vault_secrets_officer_principal_ids = ["6990a653-9076-43b3-8165-58ef599231b1"]
  state_resource_group                    = "rg-tfstate-shared"
  state_storage_account                   = "stspudossitytfshared"
  state_container                         = "tfstate"
  default_tags = {
    project = "infra"
  }
}

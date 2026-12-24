locals {
  environment                             = "shared"
  location                                = "eastus2"
  acr_sku                                 = "Basic"
  key_vault_secrets_officer_principal_ids = ["6990a653-9076-43b3-8165-58ef599231b1"]
  key_vault_secrets_user_principal_ids    = ["6da55fee-1abe-4822-9bcf-49de0a04d251"]
  state_resource_group                    = "rg-tfstate-shared"
  state_storage_account                   = "stspudossitytfshared"
  state_container                         = "tfstate"
  default_tags = {
    project = "infra"
  }
}

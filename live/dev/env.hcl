locals {
  environment                             = "dev"
  aks_vm_size                             = "Standard_D2s_v5"
  aks_node_count                          = 3
  aks_max_pods                            = 110
  aks_rbac_cluster_admin_principal_ids    = ["6990a653-9076-43b3-8165-58ef599231b1"]
  key_vault_soft_delete_retention_days    = 7
  key_vault_purge_protection_enabled      = false
  # TEMPORARY: the dev deploy identity has Key Vault Secrets Officer only to seed agent-chat secrets.
  # Remove it after agent-chat-secrets is seeded: https://github.com/spudossity/infra/pull/118
  key_vault_secrets_officer_principal_ids = ["6990a653-9076-43b3-8165-58ef599231b1", "6da55fee-1abe-4822-9bcf-49de0a04d251"]
  key_vault_secrets_user_principal_ids    = ["6da55fee-1abe-4822-9bcf-49de0a04d251"]
  location                                = "eastus2"
  state_resource_group                    = "rg-tfstate-dev"
  state_storage_account                   = "stspudossitytfstatedev"
  state_container                         = "tfstate"
  default_tags = {
    project = "infra"
  }
}

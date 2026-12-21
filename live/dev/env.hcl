locals {
  environment                          = "dev"
  aks_vm_size                          = "Standard_D2s_v5"
  aks_node_count                       = 3
  aks_max_pods                         = 110
  aks_rbac_cluster_admin_principal_ids = ["6990a653-9076-43b3-8165-58ef599231b1"]
  location                             = "eastus2"
  state_resource_group                 = "rg-tfstate-dev"
  state_storage_account                = "stspudossitytfstatedev"
  state_container                      = "tfstate"
  default_tags = {
    project = "infra"
  }
}

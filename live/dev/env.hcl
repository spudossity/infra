locals {
  environment           = "dev"
  aks_vm_size           = "Standard_D2s_v5"
  aks_node_count        = 3
  aks_max_pods          = 110
  location              = "eastus2"
  state_resource_group  = "rg-tfstate-dev"
  state_storage_account = "stspudossitytfstatedev"
  state_container       = "tfstate"
  default_tags = {
    project = "infra"
  }
}

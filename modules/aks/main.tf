# trivy:ignore:AVD-AZU-0041 API server stays public for dev: clients use dynamic residential IPs and GitHub-hosted runners, and private access or a bastion/VPN is outside the $150/mo dev budget.
resource "azurerm_kubernetes_cluster" "this" {
  name                              = var.name
  location                          = var.location
  resource_group_name               = var.resource_group_name
  dns_prefix                        = var.dns_prefix
  sku_tier                          = var.sku_tier
  kubernetes_version                = var.kubernetes_version
  oidc_issuer_enabled               = true
  workload_identity_enabled         = true
  role_based_access_control_enabled = true
  local_account_disabled            = false

  default_node_pool {
    name                         = "system"
    node_count                   = var.node_count
    vm_size                      = var.node_vm_size
    max_pods                     = var.max_pods
    os_disk_type                 = "Managed"
    os_disk_size_gb              = var.os_disk_size_gb
    only_critical_addons_enabled = false
    temporary_name_for_rotation  = "systemtmp"
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    network_policy      = "cilium"
    network_data_plane  = "cilium"
    load_balancer_sku   = "standard"
  }

  dynamic "api_server_access_profile" {
    for_each = length(var.api_server_authorized_ip_ranges) > 0 ? [1] : []
    content {
      authorized_ip_ranges = var.api_server_authorized_ip_ranges
    }
  }

  tags = merge(var.tags, {
    environment = var.environment
    managed_by  = "opentofu"
  })
}

resource "azurerm_role_assignment" "acr_pull" {
  count = var.acr_id != null ? 1 : 0

  scope                = var.acr_id
  role_definition_name = "AcrPull"
  # mock_provider leaves the computed kubelet_identity block empty; the zero GUID fallback only applies then.
  principal_id                     = one(concat(azurerm_kubernetes_cluster.this.kubelet_identity[*].object_id, ["00000000-0000-0000-0000-000000000000"]))
  skip_service_principal_aad_check = true
}

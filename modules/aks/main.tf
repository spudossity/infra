resource "azurerm_public_ip" "outbound" {
  name                = "pip-${var.name}-outbound"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = var.outbound_ip_zones

  tags = merge(var.tags, {
    environment = var.environment
    managed_by  = "opentofu"
  })
}

resource "azurerm_user_assigned_identity" "cluster" {
  name                = "id-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = merge(var.tags, {
    environment = var.environment
    managed_by  = "opentofu"
  })
}

resource "azurerm_role_assignment" "outbound_ip" {
  scope                            = azurerm_public_ip.outbound.id
  role_definition_name             = "Network Contributor"
  principal_id                     = azurerm_user_assigned_identity.cluster.principal_id
  skip_service_principal_aad_check = true
}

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
  local_account_disabled            = true

  azure_active_directory_role_based_access_control {
    tenant_id          = data.azurerm_client_config.current.tenant_id
    azure_rbac_enabled = true
  }

  default_node_pool {
    name                         = "system"
    node_count                   = var.node_count
    vm_size                      = var.node_vm_size
    max_pods                     = var.max_pods
    os_disk_type                 = "Managed"
    os_disk_size_gb              = var.os_disk_size_gb
    only_critical_addons_enabled = false
    temporary_name_for_rotation  = "systemtmp"

    upgrade_settings {
      drain_timeout_in_minutes      = 0
      max_surge                     = "10%"
      node_soak_duration_in_minutes = 0
    }
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.cluster.id]
  }

  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    network_policy      = "cilium"
    network_data_plane  = "cilium"
    load_balancer_sku   = "standard"

    load_balancer_profile {
      outbound_ip_address_ids = [azurerm_public_ip.outbound.id]
    }
  }

  depends_on = [
    azurerm_role_assignment.outbound_ip,
    azurerm_role_assignment.rbac_cluster_admin,
  ]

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

  scope                            = var.acr_id
  role_definition_name             = "AcrPull"
  principal_id                     = join("", azurerm_kubernetes_cluster.this.kubelet_identity[*].object_id)
  skip_service_principal_aad_check = true
}

data "azurerm_client_config" "current" {}

data "azurerm_resource_group" "this" {
  name = var.resource_group_name
}

resource "azurerm_role_assignment" "rbac_cluster_admin" {
  for_each = var.rbac_cluster_admin_principal_ids

  scope                = data.azurerm_resource_group.this.id
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
  principal_id         = each.value
}

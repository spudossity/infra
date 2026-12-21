mock_provider "azurerm" {
  mock_resource "azurerm_public_ip" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-dev/providers/Microsoft.Network/publicIPAddresses/pip-aks-infra-dev-outbound"
    }
  }

  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id = "22222222-2222-2222-2222-222222222222"
    }
  }

  mock_data "azurerm_resource_group" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-dev"
    }
  }

  mock_resource "azurerm_user_assigned_identity" {
    defaults = {
      id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-dev/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-aks-infra-dev"
      principal_id = "11111111-1111-1111-1111-111111111111"
    }
  }
}

variables {
  name                             = "aks-infra-dev"
  dns_prefix                       = "aks-infra-dev"
  resource_group_name              = "rg-infra-dev"
  location                         = "eastus2"
  environment                      = "dev"
  rbac_cluster_admin_principal_ids = ["6990a653-9076-43b3-8165-58ef599231b1"]
  tags = {
    project = "infra"
  }
}

run "defaults_match_dev_guardrails" {
  command = plan

  assert {
    condition     = azurerm_kubernetes_cluster.this.sku_tier == "Free"
    error_message = "SKU tier should default to Free."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.default_node_pool[0].vm_size == "Standard_B2ms"
    error_message = "Node VM size should default to Standard_B2ms."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.default_node_pool[0].node_count == 1
    error_message = "Node count should default to 1."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.default_node_pool[0].max_pods == 30
    error_message = "max_pods should default to 30."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.default_node_pool[0].os_disk_type == "Managed"
    error_message = "OS disk type should be Managed."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.default_node_pool[0].os_disk_size_gb == 64
    error_message = "OS disk size should default to 64 GiB (P6)."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.oidc_issuer_enabled && azurerm_kubernetes_cluster.this.workload_identity_enabled
    error_message = "OIDC issuer and workload identity should be enabled."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.role_based_access_control_enabled && azurerm_kubernetes_cluster.this.local_account_disabled
    error_message = "RBAC should be enabled and local accounts disabled."
  }

  assert {
    condition = (
      azurerm_kubernetes_cluster.this.network_profile[0].network_plugin == "azure" &&
      azurerm_kubernetes_cluster.this.network_profile[0].network_plugin_mode == "overlay" &&
      azurerm_kubernetes_cluster.this.network_profile[0].network_policy == "cilium" &&
      azurerm_kubernetes_cluster.this.network_profile[0].network_data_plane == "cilium"
    )
    error_message = "Network profile should use Azure CNI overlay with Cilium policy and data plane."
  }

  assert {
    condition     = length(azurerm_kubernetes_cluster.this.api_server_access_profile) == 0
    error_message = "No API server access profile should be set when no authorized IP ranges are given."
  }

  assert {
    condition     = length(azurerm_kubernetes_cluster.this.oms_agent) == 0
    error_message = "Container Insights should be omitted by default."
  }

  assert {
    condition = azurerm_kubernetes_cluster.this.tags == tomap({
      project     = "infra"
      environment = "dev"
      managed_by  = "opentofu"
    })
    error_message = "Tags should merge caller tags with environment and managed_by."
  }
}

run "no_acr_pull_without_acr_id" {
  command = plan

  assert {
    condition     = length(azurerm_role_assignment.acr_pull) == 0
    error_message = "AcrPull role assignment should not be created when acr_id is null."
  }
}

run "acr_pull_with_acr_id" {
  command = plan

  variables {
    acr_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-shared/providers/Microsoft.ContainerRegistry/registries/crspudossity"
  }

  assert {
    condition     = length(azurerm_role_assignment.acr_pull) == 1
    error_message = "AcrPull role assignment should be created when acr_id is set."
  }

  assert {
    condition     = azurerm_role_assignment.acr_pull[0].role_definition_name == "AcrPull" && azurerm_role_assignment.acr_pull[0].scope == var.acr_id
    error_message = "Role assignment should grant AcrPull on the given registry."
  }

  assert {
    condition     = azurerm_role_assignment.acr_pull[0].principal_id == join("", azurerm_kubernetes_cluster.this.kubelet_identity[*].object_id)
    error_message = "AcrPull should be granted to the kubelet identity."
  }
}

run "authorized_ip_ranges_applied" {
  command = plan

  variables {
    api_server_authorized_ip_ranges = ["203.0.113.0/24"]
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.api_server_access_profile[0].authorized_ip_ranges == toset(["203.0.113.0/24"])
    error_message = "Authorized IP ranges should be applied when provided."
  }
}

run "node_pool_overrides_applied" {
  command = plan

  variables {
    node_vm_size    = "Standard_B2as_v2"
    node_count      = 2
    max_pods        = 50
    os_disk_size_gb = 128
    sku_tier        = "Standard"
  }

  assert {
    condition = (
      azurerm_kubernetes_cluster.this.default_node_pool[0].vm_size == "Standard_B2as_v2" &&
      azurerm_kubernetes_cluster.this.default_node_pool[0].node_count == 2 &&
      azurerm_kubernetes_cluster.this.default_node_pool[0].max_pods == 50 &&
      azurerm_kubernetes_cluster.this.default_node_pool[0].os_disk_size_gb == 128 &&
      azurerm_kubernetes_cluster.this.sku_tier == "Standard"
    )
    error_message = "Explicit node pool and SKU overrides should be applied."
  }
}

run "rejects_invalid_name" {
  command = plan

  variables {
    name = "-aks-"
  }

  expect_failures = [var.name]
}

run "rejects_invalid_dns_prefix" {
  command = plan

  variables {
    dns_prefix = "aks_dev"
  }

  expect_failures = [var.dns_prefix]
}

run "rejects_blank_resource_group_name" {
  command = plan

  variables {
    resource_group_name = "  "
  }

  expect_failures = [var.resource_group_name]
}

run "rejects_blank_location" {
  command = plan

  variables {
    location = "  "
  }

  expect_failures = [var.location]
}

run "rejects_invalid_environment" {
  command = plan

  variables {
    environment = "shared"
  }

  expect_failures = [var.environment]
}

run "rejects_invalid_sku_tier" {
  command = plan

  variables {
    sku_tier = "Premium"
  }

  expect_failures = [var.sku_tier]
}

run "rejects_zero_node_count" {
  command = plan

  variables {
    node_count = 0
  }

  expect_failures = [var.node_count]
}

run "rejects_max_pods_below_minimum" {
  command = plan

  variables {
    max_pods = 5
  }

  expect_failures = [var.max_pods]
}

run "rejects_os_disk_below_minimum" {
  command = plan

  variables {
    os_disk_size_gb = 10
  }

  expect_failures = [var.os_disk_size_gb]
}

run "outbound_ip_pinned_to_zone_1_by_default" {
  command = plan

  assert {
    condition = (
      azurerm_public_ip.outbound.name == "pip-aks-infra-dev-outbound" &&
      azurerm_public_ip.outbound.sku == "Standard" &&
      azurerm_public_ip.outbound.allocation_method == "Static" &&
      azurerm_public_ip.outbound.resource_group_name == var.resource_group_name &&
      azurerm_public_ip.outbound.location == var.location
    )
    error_message = "Outbound public IP should be a Standard static IP in the cluster resource group."
  }

  assert {
    condition     = azurerm_public_ip.outbound.zones == toset(["1"])
    error_message = "Outbound public IP should default to zone 1 only, avoiding unsupported zones such as eastus2 zone 4."
  }

  assert {
    condition = azurerm_public_ip.outbound.tags == tomap({
      project     = "infra"
      environment = "dev"
      managed_by  = "opentofu"
    })
    error_message = "Outbound public IP tags should merge caller tags with environment and managed_by."
  }
}

run "cluster_uses_user_assigned_identity_with_outbound_ip_access" {
  command = plan

  assert {
    condition     = azurerm_user_assigned_identity.cluster.name == "id-aks-infra-dev" && azurerm_user_assigned_identity.cluster.resource_group_name == var.resource_group_name
    error_message = "Cluster user-assigned identity should be created in the cluster resource group."
  }

  assert {
    condition = azurerm_user_assigned_identity.cluster.tags == tomap({
      project     = "infra"
      environment = "dev"
      managed_by  = "opentofu"
    })
    error_message = "Cluster identity tags should merge caller tags with environment and managed_by."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.identity[0].type == "UserAssigned"
    error_message = "Cluster should use a user-assigned identity so Network Contributor can be granted before cluster creation."
  }

  assert {
    condition     = azurerm_role_assignment.outbound_ip.role_definition_name == "Network Contributor"
    error_message = "Cluster identity should be granted Network Contributor on the outbound public IP."
  }

  assert {
    condition     = azurerm_role_assignment.outbound_ip.scope == azurerm_public_ip.outbound.id && azurerm_role_assignment.outbound_ip.principal_id == azurerm_user_assigned_identity.cluster.principal_id
    error_message = "Network Contributor should be granted to the cluster identity on the outbound public IP."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.identity[0].identity_ids == toset([azurerm_user_assigned_identity.cluster.id])
    error_message = "Cluster identity should reference the module-owned user-assigned identity."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.network_profile[0].load_balancer_profile[0].outbound_ip_address_ids == toset([azurerm_public_ip.outbound.id])
    error_message = "Load balancer should use the zone-pinned outbound public IP instead of an AKS-managed one."
  }
}

run "outbound_ip_zones_override_applied" {
  command = plan

  variables {
    outbound_ip_zones = ["1", "2"]
  }

  assert {
    condition     = azurerm_public_ip.outbound.zones == toset(["1", "2"])
    error_message = "Explicit outbound_ip_zones should be applied to the outbound public IP."
  }
}

run "rejects_unsupported_outbound_ip_zone" {
  command = plan

  variables {
    outbound_ip_zones = ["4"]
  }

  expect_failures = [var.outbound_ip_zones]
}

run "rejects_empty_outbound_ip_zones" {
  command = plan

  variables {
    outbound_ip_zones = []
  }

  expect_failures = [var.outbound_ip_zones]
}

run "entra_rbac_enabled_with_tenant_from_client_config" {
  command = plan

  assert {
    condition     = azurerm_kubernetes_cluster.this.azure_active_directory_role_based_access_control[0].azure_rbac_enabled
    error_message = "Entra integration should use Azure RBAC for Kubernetes authorization."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.azure_active_directory_role_based_access_control[0].tenant_id == data.azurerm_client_config.current.tenant_id
    error_message = "Entra tenant should come from the current client config."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.azure_active_directory_role_based_access_control[0].admin_group_object_ids == null
    error_message = "Cluster admin should come from Azure RBAC assignments, not admin groups."
  }
}

run "cluster_admin_assigned_to_single_principal_on_resource_group" {
  command = plan

  assert {
    condition     = length(azurerm_role_assignment.rbac_cluster_admin) == 1
    error_message = "One cluster admin principal should create one role assignment."
  }

  assert {
    condition     = azurerm_role_assignment.rbac_cluster_admin["6990a653-9076-43b3-8165-58ef599231b1"].principal_id == "6990a653-9076-43b3-8165-58ef599231b1"
    error_message = "The role assignment principal should be the configured object ID."
  }

  assert {
    condition = alltrue([
      for a in azurerm_role_assignment.rbac_cluster_admin :
      a.role_definition_name == "Azure Kubernetes Service RBAC Cluster Admin" && a.scope == data.azurerm_resource_group.this.id
    ])
    error_message = "Cluster admin should be granted on the cluster resource group so it can be created before the cluster update."
  }
}

run "cluster_admin_assigned_per_principal_on_resource_group" {
  command = plan

  variables {
    rbac_cluster_admin_principal_ids = [
      "6990a653-9076-43b3-8165-58ef599231b1",
      "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa",
    ]
  }

  assert {
    condition     = length(azurerm_role_assignment.rbac_cluster_admin) == 2
    error_message = "Each cluster admin principal should get its own role assignment."
  }

  assert {
    condition = alltrue([
      for a in azurerm_role_assignment.rbac_cluster_admin :
      a.role_definition_name == "Azure Kubernetes Service RBAC Cluster Admin" && a.scope == data.azurerm_resource_group.this.id
    ])
    error_message = "Every cluster admin assignment should use the Cluster Admin role on the resource group."
  }
}

run "duplicate_cluster_admin_principals_collapse" {
  command = plan

  variables {
    rbac_cluster_admin_principal_ids = [
      "6990a653-9076-43b3-8165-58ef599231b1",
      "6990a653-9076-43b3-8165-58ef599231b1",
    ]
  }

  assert {
    condition     = length(azurerm_role_assignment.rbac_cluster_admin) == 1
    error_message = "Duplicate principal IDs should not create duplicate role assignments."
  }
}

run "rejects_empty_cluster_admin_principals" {
  command = plan

  variables {
    rbac_cluster_admin_principal_ids = []
  }

  expect_failures = [var.rbac_cluster_admin_principal_ids]
}

run "rejects_cluster_admin_upn_instead_of_object_id" {
  command = plan

  variables {
    rbac_cluster_admin_principal_ids = ["justin@example.com"]
  }

  expect_failures = [var.rbac_cluster_admin_principal_ids]
}

mock_provider "azurerm" {
  mock_resource "azurerm_public_ip" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-dev/providers/Microsoft.Network/publicIPAddresses/pip-aks-infra-dev-ingress"
    }
  }

  mock_data "azurerm_user_assigned_identity" {
    defaults = {
      id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-dev/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-aks-infra-dev"
      principal_id = "11111111-1111-1111-1111-111111111111"
    }
  }
}

variables {
  name                                 = "pip-aks-infra-dev-ingress"
  resource_group_name                  = "rg-infra-dev"
  location                             = "eastus2"
  environment                          = "dev"
  domain_name_label                    = "spudossity-aks-eastus2-01-dev"
  cluster_identity_name                = "id-aks-infra-dev"
  cluster_identity_resource_group_name = "rg-infra-dev"
  tags = {
    project = "infra"
  }
}

run "ingress_ip_static_standard_with_dns_label" {
  command = plan

  assert {
    condition = (
      azurerm_public_ip.ingress.name == "pip-aks-infra-dev-ingress" &&
      azurerm_public_ip.ingress.sku == "Standard" &&
      azurerm_public_ip.ingress.allocation_method == "Static" &&
      azurerm_public_ip.ingress.resource_group_name == "rg-infra-dev" &&
      azurerm_public_ip.ingress.location == "eastus2"
    )
    error_message = "Ingress public IP should be a Standard static IP named pip-aks-infra-dev-ingress in rg-infra-dev."
  }

  assert {
    condition     = azurerm_public_ip.ingress.domain_name_label == "spudossity-aks-eastus2-01-dev"
    error_message = "Ingress public IP should carry the DNS label spudossity-aks-eastus2-01-dev."
  }

  assert {
    condition     = azurerm_public_ip.ingress.zones == toset(["1"])
    error_message = "Ingress public IP should default to zone 1 only, matching the aks outbound IP."
  }

  assert {
    condition = azurerm_public_ip.ingress.tags == tomap({
      project     = "infra"
      environment = "dev"
      managed_by  = "opentofu"
    })
    error_message = "Tags should merge caller tags with environment and managed_by."
  }
}

run "ingress_ip_network_contributor_scoped_to_ip" {
  command = plan

  assert {
    condition     = azurerm_role_assignment.ingress_ip.role_definition_name == "Network Contributor"
    error_message = "Cluster identity should be granted Network Contributor."
  }

  assert {
    condition     = azurerm_role_assignment.ingress_ip.scope == azurerm_public_ip.ingress.id
    error_message = "Network Contributor should be scoped to the ingress public IP only."
  }

  assert {
    condition     = azurerm_role_assignment.ingress_ip.principal_id == data.azurerm_user_assigned_identity.cluster.principal_id
    error_message = "Network Contributor should be granted to the cluster identity."
  }

  assert {
    condition     = data.azurerm_user_assigned_identity.cluster.name == "id-aks-infra-dev" && data.azurerm_user_assigned_identity.cluster.resource_group_name == "rg-infra-dev"
    error_message = "Cluster identity should be looked up as id-aks-infra-dev in rg-infra-dev."
  }
}

run "ingress_ip_zones_override_applied" {
  command = plan

  variables {
    zones = ["1", "2"]
  }

  assert {
    condition     = azurerm_public_ip.ingress.zones == toset(["1", "2"])
    error_message = "Explicit zones should be applied to the ingress public IP."
  }
}

run "rejects_unsupported_zone" {
  command = plan

  variables {
    zones = ["4"]
  }

  expect_failures = [var.zones]
}

run "rejects_invalid_domain_name_label" {
  command = plan

  variables {
    domain_name_label = "Bad_Label"
  }

  expect_failures = [var.domain_name_label]
}

run "rejects_blank_cluster_identity_name" {
  command = plan

  variables {
    cluster_identity_name = "  "
  }

  expect_failures = [var.cluster_identity_name]
}

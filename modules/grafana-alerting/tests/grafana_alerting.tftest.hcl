mock_provider "azurerm" {
  mock_data "azurerm_key_vault_secret" {
    defaults = {
      value = "mock-secret"
    }
  }
}

mock_provider "grafana" {}

variables {
  grafana_cloud_url   = "https://example.grafana.net"
  dev_key_vault_id    = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-dev/providers/Microsoft.KeyVault/vaults/kv-spudossity-dev"
  shared_key_vault_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-infra-shared/providers/Microsoft.KeyVault/vaults/kv-spudossity-shared"
}

run "defaults" {
  command = plan

  assert {
    condition     = toset(keys(grafana_folder.this)) == toset(["platform", "gatekeeper"])
    error_message = "Expected the Platform and Gatekeeper folders."
  }

  assert {
    condition     = toset(keys(grafana_rule_group.this)) == toset(["argocd", "external-secrets", "gatekeeper", "renovate"])
    error_message = "Expected the four rule groups."
  }

  assert {
    condition     = sum([for g in grafana_rule_group.this : length(g.rule)]) == 6
    error_message = "Expected six rules across the groups."
  }

  assert {
    condition = alltrue([
      for g in grafana_rule_group.this : alltrue([
        for r in g.rule : r.is_paused == true && r.labels["notify"] == "lead-engineer" && r.no_data_state == "OK" && r.exec_err_state == "Error"
      ])
    ])
    error_message = "Every rule should be paused, routed to lead-engineer, OK on no data, and Error on a failed evaluation."
  }

  assert {
    condition = alltrue([
      for g in grafana_rule_group.this : alltrue([
        for r in g.rule : r.data[0].datasource_uid != "grafanacloud-prom" || jsonencode(jsondecode(r.data[0].model).instant) == "true"
      ])
    ])
    error_message = "Prometheus queries must set instant as a boolean true, not a string."
  }

  assert {
    condition = alltrue([
      for g in grafana_rule_group.this : alltrue([
        for r in g.rule : contains(["grafanacloud-prom", "grafanacloud-logs"], r.data[0].datasource_uid) && r.data[1].datasource_uid == "__expr__"
      ])
    ])
    error_message = "Queries should use the Grafana Cloud datasource UIDs."
  }

  assert {
    condition     = one(grafana_rule_group.this["renovate"].rule).for == "0s" && strcontains(one(grafana_rule_group.this["renovate"].rule).data[0].model, "k8s-events")
    error_message = "RenovateJobFailed should fire immediately and select the k8s-events stream."
  }

  assert {
    condition     = one(grafana_notification_policy.this.policy).contact_point == "lead-engineer-webhook" && one(one(grafana_notification_policy.this.policy).matcher).value == "lead-engineer"
    error_message = "The notify=lead-engineer route should go to the webhook contact point."
  }

  assert {
    condition     = grafana_notification_policy.this.contact_point == "lead-engineer-webhook"
    error_message = "Unrouted alerts should fall back to the webhook contact point."
  }
}

run "unpaused" {
  command = plan

  variables {
    rules_paused = false
  }

  assert {
    condition     = alltrue([for g in grafana_rule_group.this : alltrue([for r in g.rule : r.is_paused == false])])
    error_message = "rules_paused = false should unpause every rule."
  }
}

run "rejects_blank_dev_key_vault_id" {
  command = plan
  variables { dev_key_vault_id = "  " }
  expect_failures = [var.dev_key_vault_id]
}

run "rejects_blank_shared_key_vault_id" {
  command = plan
  variables { shared_key_vault_id = "  " }
  expect_failures = [var.shared_key_vault_id]
}

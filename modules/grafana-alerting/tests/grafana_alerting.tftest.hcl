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
    condition     = toset(keys(grafana_rule_group.this)) == toset(["argocd", "dependency-steward", "external-secrets", "gatekeeper", "renovate"])
    error_message = "Expected the five rule groups."
  }

  assert {
    condition     = sum([for g in grafana_rule_group.this : length(g.rule)]) == 7
    error_message = "Expected seven rules across the groups."
  }

  assert {
    condition = alltrue([
      for g in grafana_rule_group.this : alltrue([
        for r in g.rule : r.is_paused == true && r.labels["notify"] == "lead-engineer"
      ])
    ])
    error_message = "Every rule should be paused and routed to lead-engineer."
  }

  # Every rule, by uid, is OK on no data and Error on a failed evaluation. The
  # uid set is exact, so a new rule must be added here too.
  assert {
    condition = {
      for r in flatten([for g in grafana_rule_group.this : g.rule]) : r.uid => "${r.no_data_state}/${r.exec_err_state}"
      } == {
      argocd_app_unhealthy         = "OK/Error"
      argocd_app_out_of_sync       = "OK/Error"
      steward_schedule_overdue     = "OK/Error"
      eso_externalsecret_not_ready = "OK/Error"
      gatekeeper_violation         = "OK/Error"
      gatekeeper_deny_violations   = "OK/Error"
      renovate_job_failed          = "OK/Error"
    }
    error_message = "Every rule should be OK on no data and Error on a failed evaluation, and the rule uids should be exactly the seven known ones."
  }

  assert {
    condition     = grafana_rule_group.this["dependency-steward"].name == "dependency-steward" && grafana_rule_group.this["dependency-steward"].interval_seconds == 60
    error_message = "The dependency-steward group should be named and evaluated every 60s."
  }

  assert {
    condition = (
      one(grafana_rule_group.this["dependency-steward"].rule).uid == "steward_schedule_overdue" &&
      one(grafana_rule_group.this["dependency-steward"].rule).name == "StewardScheduleOverdue" &&
      one(grafana_rule_group.this["dependency-steward"].rule).for == "10m" &&
      one(grafana_rule_group.this["dependency-steward"].rule).labels["source"] == "dependency-steward" &&
      one(grafana_rule_group.this["dependency-steward"].rule).annotations["summary"] == "Dependency steward schedule has had no run within interval + 30m, or the steward stopped reporting while the cluster is up"
    )
    error_message = "StewardScheduleOverdue should carry the uid, title, 10m for, source label, and summary from the design."
  }

  assert {
    condition = (
      one(grafana_rule_group.this["dependency-steward"].rule).data[0].datasource_uid == "grafanacloud-prom" &&
      one(grafana_rule_group.this["dependency-steward"].rule).data[0].relative_time_range[0].from == 300 &&
      jsondecode(one(grafana_rule_group.this["dependency-steward"].rule).data[0].model).expr == "max(steward_schedule_overdue) or on() (count(argocd_app_info) * 0 + 1 unless on() count(steward_schedule_overdue))" &&
      jsondecode(one(grafana_rule_group.this["dependency-steward"].rule).data[0].model).instant == true &&
      one(grafana_rule_group.this["dependency-steward"].rule).data[1].datasource_uid == "__expr__" &&
      jsondecode(one(grafana_rule_group.this["dependency-steward"].rule).data[1].model).conditions[0].evaluator.type == "gt" &&
      jsondecode(one(grafana_rule_group.this["dependency-steward"].rule).data[1].model).conditions[0].evaluator.params[0] == 0
    )
    error_message = "StewardScheduleOverdue should be an instant cluster-aware steward query over 300s with a > 0 threshold."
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

# Folders and dashboard UIDs are computed, so this run applies against the mocked provider.
run "dashboards" {
  command = apply

  assert {
    condition     = toset(module.dashboards.dashboard_uids) == toset(["argocd-sync-health", "cluster-pod-health", "external-secrets", "gatekeeper-violations", "genai-agents", "temporal"])
    error_message = "Expected exactly the six dashboards, keyed by their JSON uid."
  }

  assert {
    condition     = length(module.dashboards.dashboards) == 6
    error_message = "Expected six grafana_dashboard resources."
  }

  assert {
    condition = alltrue([
      for k, d in module.dashboards.dashboards :
      d.folder == (k == "gatekeeper-violations" ? grafana_folder.this["gatekeeper"].uid : grafana_folder.this["platform"].uid)
    ])
    error_message = "gatekeeper-violations should be in the Gatekeeper folder and the other five in Platform."
  }

  assert {
    condition     = alltrue([for d in module.dashboards.dashboards : d.overwrite == false])
    error_message = "Dashboards must set overwrite = false so a UID collision fails the apply."
  }

  assert {
    condition = alltrue([
      for d in module.dashboards.dashboards :
      !strcontains(d.config_json, "\"uid\":\"prometheus\"") && !strcontains(d.config_json, "\"uid\":\"loki\"") && !strcontains(d.config_json, "\"uid\":\"tempo\"")
    ])
    error_message = "No rendered dashboard may keep an in-cluster datasource UID."
  }

  assert {
    condition     = strcontains(module.dashboards.dashboards["temporal"].config_json, "\"uid\":\"temporal\"")
    error_message = "The temporal dashboard must keep its own uid; the remap must not touch it."
  }

  assert {
    condition = alltrue([
      for k, d in module.dashboards.dashboards :
      jsondecode(d.config_json).uid == k && alltrue([for p in jsondecode(d.config_json).panels : contains(["grafanacloud-prom", "grafanacloud-logs", "grafanacloud-traces"], p.datasource.uid)])
    ])
    error_message = "Each dashboard keeps its explicit uid and every panel datasource uid is a Grafana Cloud UID."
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

# Consumed by the grafana provider block that Terragrunt generates
# (live/_envcommon/grafana-cloud.hcl, same pattern as root.hcl for azurerm).
# tflint only scans the module dir, so it cannot see that reference.
# tflint-ignore: terraform_unused_declarations
data "azurerm_key_vault_secret" "grafana_cloud_sa_token" {
  name         = "grafana-cloud-sa-token"
  key_vault_id = var.dev_key_vault_id
}

data "azurerm_key_vault_secret" "webhook_url" {
  name         = "lead-engineer-webhook-url"
  key_vault_id = var.shared_key_vault_id
}

data "azurerm_key_vault_secret" "webhook_secret" {
  name         = "lead-engineer-webhook-secret"
  key_vault_id = var.shared_key_vault_id
}

locals {
  folders = {
    platform   = "Platform"
    gatekeeper = "Gatekeeper"
  }

  # Mirrors the otel-lgtm provisioning in gitops apps/otel-backend/base/grafana/alerting.
  groups = {
    argocd = {
      folder = "platform"
      rules = {
        argocd_app_unhealthy = {
          title      = "ArgoCDAppUnhealthy"
          datasource = "prometheus"
          from       = 300
          expr       = "argocd_app_info{health_status!=\"Healthy\"}"
          for        = "15m"
          source     = "argocd"
          summary    = "Argo CD Application {{ $labels.name }} ({{ $labels.dest_namespace }}) health is {{ $labels.health_status }} for 15m"
        }
        argocd_app_out_of_sync = {
          title      = "ArgoCDAppOutOfSync"
          datasource = "prometheus"
          from       = 300
          expr       = "argocd_app_info{sync_status!=\"Synced\"}"
          for        = "15m"
          source     = "argocd"
          summary    = "Argo CD Application {{ $labels.name }} ({{ $labels.dest_namespace }}) sync status is {{ $labels.sync_status }} for 15m"
        }
      }
    }
    dependency-steward = {
      folder = "platform"
      rules = {
        steward_schedule_overdue = {
          title      = "StewardScheduleOverdue"
          datasource = "prometheus"
          from       = 300
          expr       = "max(steward_schedule_overdue) or on() (count(argocd_app_info) * 0 + 1 unless on() count(steward_schedule_overdue))"
          for        = "10m"
          source     = "dependency-steward"
          summary    = "Dependency steward schedule has had no run within interval + 30m, or the steward stopped reporting while the cluster is up"
        }
      }
    }
    external-secrets = {
      folder = "platform"
      rules = {
        eso_externalsecret_not_ready = {
          title      = "ExternalSecretNotReady"
          datasource = "prometheus"
          from       = 300
          expr       = "externalsecret_status_condition{condition=\"Ready\",status=\"False\"}"
          for        = "10m"
          source     = "external-secrets"
          summary    = "ExternalSecret {{ $labels.namespace }}/{{ $labels.name }} is not Ready (Key Vault sync failing)"
        }
      }
    }
    gatekeeper = {
      folder = "gatekeeper"
      rules = {
        gatekeeper_violation = {
          title      = "GatekeeperViolation"
          datasource = "logs"
          from       = 300
          expr       = <<-EOT
            sum by (constraint_kind, constraint_name, constraint_action,
                    resource_namespace, resource_kind, resource_name) (
              count_over_time(
                {k8s_namespace_name="gatekeeper-system", k8s_container_name="manager"}
                | json
                | process="audit" and event_type="violation_audited" [5m]
              )
            )
          EOT
          for        = "10m"
          source     = "gatekeeper-audit"
          summary    = "{{ $labels.resource_namespace }}/{{ $labels.resource_kind }}/{{ $labels.resource_name }} violates {{ $labels.constraint_kind }}/{{ $labels.constraint_name }} ({{ $labels.constraint_action }})"
        }
        gatekeeper_deny_violations = {
          title      = "GatekeeperDenyViolations"
          datasource = "prometheus"
          from       = 300
          expr       = "sum(gatekeeper_violations{enforcement_action=\"deny\"})"
          for        = "10m"
          source     = "gatekeeper-audit"
          summary    = "Gatekeeper audit reports deny-mode violations"
        }
      }
    }
    renovate = {
      folder = "platform"
      rules = {
        renovate_job_failed = {
          title      = "RenovateJobFailed"
          datasource = "logs"
          from       = 900
          expr       = <<-EOT
            sum by (object_involvedObject_namespace, object_involvedObject_name, object_reason) (
              count_over_time(
                {service_name="k8s-events", k8s_namespace_name="renovate"}
                | k8s_resource_name="events"
                | json
                | type!="DELETED"
                | object_type="Warning"
                | object_involvedObject_kind="Job"
                | object_reason=~"BackoffLimitExceeded|DeadlineExceeded" [15m]
              )
            )
          EOT
          for        = "0s"
          source     = "renovate"
          summary    = "Renovate Job {{ $labels.object_involvedObject_namespace }}/{{ $labels.object_involvedObject_name }} failed ({{ $labels.object_reason }})"
        }
      }
    }
  }

  datasource_uids = {
    prometheus = var.prometheus_datasource_uid
    logs       = var.logs_datasource_uid
  }
}

resource "grafana_folder" "this" {
  for_each = local.folders

  title = each.value
}

resource "grafana_rule_group" "this" {
  for_each = local.groups

  name             = each.key
  folder_uid       = grafana_folder.this[each.value.folder].uid
  interval_seconds = 60

  dynamic "rule" {
    for_each = each.value.rules

    content {
      uid            = rule.key
      name           = rule.value.title
      condition      = "C"
      for            = rule.value.for
      no_data_state  = "OK"
      exec_err_state = "Error"
      is_paused      = var.rules_paused

      labels = {
        alertname = rule.value.title
        source    = rule.value.source
        notify    = "lead-engineer"
      }

      annotations = {
        summary = rule.value.summary
      }

      data {
        ref_id         = "A"
        datasource_uid = local.datasource_uids[rule.value.datasource]
        # The provider reads queryType back from the model into query_type, so
        # leaving it unset plans "instant" -> null on every run. Prometheus
        # rules carry no queryType in the model and read back null.
        query_type = rule.value.datasource == "prometheus" ? null : "instant"

        relative_time_range {
          from = rule.value.from
          to   = 0
        }

        # Each branch pairs one typed attribute with {}. A ternary between
        # { instant = true } and { queryType = "instant" } would unify to
        # map(string) and encode instant as the string "true".
        model = jsonencode(merge(
          { refId = "A", expr = rule.value.expr },
          rule.value.datasource == "prometheus" ? { instant = true } : {},
          rule.value.datasource == "prometheus" ? {} : { queryType = "instant" },
        ))
      }

      data {
        ref_id         = "C"
        datasource_uid = "__expr__"

        relative_time_range {
          from = 0
          to   = 0
        }

        model = jsonencode({
          refId      = "C"
          type       = "threshold"
          expression = "A"
          conditions = [{ evaluator = { type = "gt", params = [0] } }]
        })
      }
    }
  }
}

resource "grafana_contact_point" "lead_engineer_webhook" {
  name = "lead-engineer-webhook"

  webhook {
    url                       = data.azurerm_key_vault_secret.webhook_url.value
    http_method               = "POST"
    authorization_scheme      = "Bearer"
    authorization_credentials = data.azurerm_key_vault_secret.webhook_secret.value
    max_alerts                = 0
    disable_resolve_message   = false
  }
}

# Singleton: this replaces the stack's whole notification policy tree.
resource "grafana_notification_policy" "this" {
  contact_point = grafana_contact_point.lead_engineer_webhook.name
  group_by      = ["grafana_folder", "alertname"]

  policy {
    contact_point   = grafana_contact_point.lead_engineer_webhook.name
    group_by        = ["alertname", "constraint_kind", "constraint_name", "namespace", "name"]
    group_wait      = "2m"
    group_interval  = "10m"
    repeat_interval = "1d"

    matcher {
      label = "notify"
      match = "="
      value = "lead-engineer"
    }
  }
}

module "dashboards" {
  source      = "../grafana-dashboards"
  folder_uids = { for k, f in grafana_folder.this : k => f.uid }
}

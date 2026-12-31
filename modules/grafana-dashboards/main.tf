locals {
  # Dashboard UID (also the JSON file name) to folder key.
  dashboards = {
    "argocd-sync-health"    = "platform"
    "cluster-pod-health"    = "platform"
    "external-secrets"      = "platform"
    "gatekeeper-violations" = "gatekeeper"
    "genai-agents"          = "platform"
    "temporal"              = "platform"
  }

  # The in-cluster JSONs name the datasource by type. Grafana Cloud uses fixed UIDs.
  datasource_uids = {
    prometheus = "grafanacloud-prom"
    loki       = "grafanacloud-logs"
    tempo      = "grafanacloud-traces"
  }

  source = { for uid, _ in local.dashboards : uid => jsondecode(file("${path.module}/dashboards/${uid}.json")) }

  # Only panels[].datasource.uid is rewritten, by walking the decoded JSON. A
  # string replace would also hit the dashboard's own "uid": "temporal". An
  # unknown datasource UID fails the plan at the map lookup.
  remapped = {
    for uid, d in local.source : uid => merge(d, {
      panels = [for p in d.panels : merge(p, {
        datasource = merge(p.datasource, { uid = local.datasource_uids[p.datasource.uid] })
      })]
    })
  }
}

resource "grafana_dashboard" "this" {
  for_each = local.dashboards

  folder      = var.folder_uids[each.value]
  config_json = jsonencode(local.remapped[each.key])
  # Fail instead of replacing a same-UID dashboard that exists outside this state.
  overwrite = false
}

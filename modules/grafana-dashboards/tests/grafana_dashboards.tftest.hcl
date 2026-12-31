mock_provider "grafana" {}

variables {
  folder_uids = {
    platform   = "folder-platform"
    gatekeeper = "folder-gatekeeper"
  }
}

# The mocked provider generates the computed uid attribute, so UIDs are asserted
# from the rendered JSON, never from grafana_dashboard.this[*].uid.
run "dashboards" {
  command = plan

  assert {
    condition     = length(grafana_dashboard.this) == 6
    error_message = "Expected six grafana_dashboard resources."
  }

  assert {
    condition     = toset([for d in grafana_dashboard.this : jsondecode(d.config_json).uid]) == toset(["argocd-sync-health", "cluster-pod-health", "external-secrets", "gatekeeper-violations", "genai-agents", "temporal"])
    error_message = "Expected exactly the six dashboard UIDs in the rendered JSON."
  }

  assert {
    condition     = alltrue([for k, d in grafana_dashboard.this : jsondecode(d.config_json).uid == k])
    error_message = "Each resource key must equal the dashboard's own uid."
  }

  assert {
    condition     = alltrue([for k, d in grafana_dashboard.this : d.folder == (k == "gatekeeper-violations" ? "folder-gatekeeper" : "folder-platform")])
    error_message = "gatekeeper-violations must use folder_uids.gatekeeper and the other five folder_uids.platform."
  }

  assert {
    condition     = length([for d in grafana_dashboard.this : d if d.folder == "folder-platform"]) == 5 && length([for d in grafana_dashboard.this : d if d.folder == "folder-gatekeeper"]) == 1
    error_message = "Expected 5 dashboards in the platform folder and 1 in the gatekeeper folder."
  }

  assert {
    condition     = alltrue([for d in grafana_dashboard.this : d.overwrite == false])
    error_message = "Dashboards must set overwrite = false so a UID collision fails the apply."
  }

  assert {
    condition = alltrue([
      for d in grafana_dashboard.this :
      !strcontains(d.config_json, "\"uid\":\"prometheus\"") && !strcontains(d.config_json, "\"uid\":\"loki\"") && !strcontains(d.config_json, "\"uid\":\"tempo\"")
    ])
    error_message = "No rendered dashboard may keep an in-cluster datasource UID."
  }

  assert {
    condition     = strcontains(grafana_dashboard.this["temporal"].config_json, "\"uid\":\"temporal\"")
    error_message = "The temporal dashboard must keep its own uid; the remap must not touch it."
  }

  assert {
    condition = alltrue([
      for d in grafana_dashboard.this :
      alltrue([for p in jsondecode(d.config_json).panels : contains(["grafanacloud-prom", "grafanacloud-logs", "grafanacloud-traces"], p.datasource.uid)])
    ])
    error_message = "Every panel datasource uid must be a Grafana Cloud UID."
  }
}

output "dashboard_uids" {
  description = "UIDs of the managed dashboards."
  value       = [for d in grafana_dashboard.this : d.uid]
}

# Not in the issue contract. tofu test in grafana-alerting cannot read resources
# inside a child module, so the assertions read these attributes from here.
output "dashboards" {
  description = "Managed dashboards keyed by dashboard UID, with folder, overwrite flag and rendered JSON."
  value = {
    for k, d in grafana_dashboard.this : k => {
      folder      = d.folder
      overwrite   = d.overwrite
      config_json = d.config_json
    }
  }
}

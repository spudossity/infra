output "dashboard_uids" {
  description = "UIDs of the managed dashboards."
  value       = [for d in grafana_dashboard.this : d.uid]
}

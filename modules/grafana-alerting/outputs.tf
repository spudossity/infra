output "folder_uids" {
  description = "Grafana folder UIDs keyed by folder."
  value       = { for k, f in grafana_folder.this : k => f.uid }
}

output "rule_group_names" {
  description = "Names of the managed rule groups."
  value       = [for g in grafana_rule_group.this : g.name]
}

output "contact_point_name" {
  description = "Name of the Lead Engineer webhook contact point."
  value       = grafana_contact_point.lead_engineer_webhook.name
}

variable "dev_key_vault_id" {
  description = "Resource ID of the Key Vault holding grafana-cloud-url and grafana-cloud-sa-token (the grafana provider auth)."
  type        = string

  validation {
    condition     = trimspace(var.dev_key_vault_id) != ""
    error_message = "dev_key_vault_id must be a non-empty string."
  }
}

variable "shared_key_vault_id" {
  description = "Resource ID of the Key Vault holding lead-engineer-webhook-url and lead-engineer-webhook-secret."
  type        = string

  validation {
    condition     = trimspace(var.shared_key_vault_id) != ""
    error_message = "shared_key_vault_id must be a non-empty string."
  }
}

variable "prometheus_datasource_uid" {
  description = "UID of the Grafana Cloud Prometheus datasource."
  type        = string
  default     = "grafanacloud-prom"
}

variable "logs_datasource_uid" {
  description = "UID of the Grafana Cloud Loki datasource."
  type        = string
  default     = "grafanacloud-logs"
}

variable "rules_paused" {
  description = "Create every alert rule paused. Set to false to cut paging over to Grafana Cloud."
  type        = bool
  default     = true
}

variable "root_contact_point" {
  description = "Receiver for alerts that match no route. Grafana Cloud's default contact point; it must exist in the stack."
  type        = string
  default     = "grafana-default-email"
}

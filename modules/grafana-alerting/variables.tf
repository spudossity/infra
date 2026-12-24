# Consumed by the grafana provider block that Terragrunt generates
# (live/_envcommon/grafana-cloud.hcl); tflint only scans the module dir.
# tflint-ignore: terraform_unused_declarations
variable "grafana_cloud_url" {
  description = "Grafana Cloud stack URL (the grafana provider url). Not a secret."
  type        = string

  validation {
    condition     = can(regex("^https://", var.grafana_cloud_url))
    error_message = "grafana_cloud_url must be an https:// URL."
  }
}

variable "dev_key_vault_id" {
  description = "Resource ID of the Key Vault holding grafana-cloud-sa-token (the grafana provider auth)."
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

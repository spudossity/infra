variable "folder_uids" {
  description = "Grafana folder UIDs the dashboards are placed in, keyed by folder."
  type = object({
    platform   = string
    gatekeeper = string
  })
}

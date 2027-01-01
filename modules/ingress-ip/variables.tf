variable "name" {
  description = "Name of the ingress public IP."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9._-]{0,78}[a-zA-Z0-9_]$", var.name))
    error_message = "Public IP name must be 2-80 characters: alphanumerics, '.', '_' or '-', starting with an alphanumeric and ending with an alphanumeric or '_'."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group that holds the ingress public IP (the cluster resource group)."
  type        = string

  validation {
    condition     = trimspace(var.resource_group_name) != ""
    error_message = "Resource group name must be a non-empty string."
  }
}

variable "location" {
  description = "Azure region for the ingress public IP."
  type        = string

  validation {
    condition     = trimspace(var.location) != ""
    error_message = "Location must be a non-empty string."
  }
}

variable "environment" {
  description = "Deployment environment. One of dev, staging, prod."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of dev, staging, prod."
  }
}

variable "domain_name_label" {
  description = "DNS label for the public IP, giving <label>.<location>.cloudapp.azure.com. Must be unique in the region."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,61}[a-z0-9]$", var.domain_name_label))
    error_message = "Domain name label must be 3-63 characters: lowercase letters, digits and hyphens, starting with a letter and ending with a letter or digit."
  }
}

variable "zones" {
  description = "Availability zones for the ingress Standard Public IP (same pattern as the aks outbound IP; pinned explicitly to avoid unsupported zones like eastus2 zone 4)."
  type        = list(string)
  default     = ["1"]

  validation {
    condition     = length(var.zones) >= 1 && alltrue([for z in var.zones : contains(["1", "2", "3"], z)])
    error_message = "zones must contain 1-3 valid zones from [\"1\", \"2\", \"3\"]."
  }
}

variable "cluster_identity_name" {
  description = "Name of the AKS control plane user-assigned identity that receives Network Contributor on the IP. Must already exist (created by the aks unit)."
  type        = string

  validation {
    condition     = trimspace(var.cluster_identity_name) != ""
    error_message = "Cluster identity name must be a non-empty string."
  }
}

variable "cluster_identity_resource_group_name" {
  description = "Name of the resource group containing the AKS control plane identity."
  type        = string

  validation {
    condition     = trimspace(var.cluster_identity_resource_group_name) != ""
    error_message = "Cluster identity resource group name must be a non-empty string."
  }
}

variable "tags" {
  description = "Additional tags merged onto the public IP."
  type        = map(string)
  default     = {}
}

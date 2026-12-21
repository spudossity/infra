variable "name" {
  description = "Name of the AKS cluster."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]{0,61}[a-zA-Z0-9]$", var.name))
    error_message = "Cluster name must be 2-63 alphanumeric/hyphen characters."
  }
}

variable "dns_prefix" {
  description = "DNS prefix for the AKS cluster."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]{0,52}[a-zA-Z0-9]$", var.dns_prefix))
    error_message = "DNS prefix must be 2-54 alphanumeric/hyphen characters."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group containing the AKS cluster."
  type        = string

  validation {
    condition     = trimspace(var.resource_group_name) != ""
    error_message = "Resource group name must be a non-empty string."
  }
}

variable "location" {
  description = "Azure region for the AKS cluster."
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

variable "sku_tier" {
  description = "AKS control plane SKU tier."
  type        = string
  default     = "Free"

  validation {
    condition     = contains(["Free", "Standard"], var.sku_tier)
    error_message = "SKU tier must be Free or Standard."
  }
}

variable "kubernetes_version" {
  description = "Optional Kubernetes version (null uses Azure's default supported version)."
  type        = string
  default     = null
}

variable "node_vm_size" {
  description = "VM size for the default system node pool."
  type        = string
  default     = "Standard_B2ms"
}

variable "node_count" {
  description = "Node count for the default node pool."
  type        = number
  default     = 1

  validation {
    condition     = var.node_count >= 1 && var.node_count <= 10
    error_message = "Node count must be between 1 and 10."
  }
}

variable "max_pods" {
  description = "Maximum pods per node (lowered from 250 to reduce kubelet RAM reservation)."
  type        = number
  default     = 30

  validation {
    condition     = var.max_pods >= 10 && var.max_pods <= 250
    error_message = "max_pods must be between 10 and 250."
  }
}

variable "os_disk_size_gb" {
  description = "OS disk size in GB for default node pool (64 GiB = P6 vs default 128 GiB P10)."
  type        = number
  default     = 64

  validation {
    condition     = var.os_disk_size_gb >= 30 && var.os_disk_size_gb <= 2048
    error_message = "os_disk_size_gb must be between 30 and 2048."
  }
}

variable "acr_id" {
  description = "Optional Azure Container Registry resource ID to grant AcrPull to the kubelet identity."
  type        = string
  default     = null
}

variable "api_server_authorized_ip_ranges" {
  description = "Optional list of CIDR ranges authorized to reach the AKS API server."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Additional tags merged onto the AKS cluster."
  type        = map(string)
  default     = {}
}

variable "outbound_ip_zones" {
  description = "Availability zones for the cluster's outbound Standard Public IP (pinned explicitly to avoid unsupported zones like eastus2 zone 4)."
  type        = list(string)
  default     = ["1"]

  validation {
    condition     = length(var.outbound_ip_zones) >= 1 && alltrue([for z in var.outbound_ip_zones : contains(["1", "2", "3"], z)])
    error_message = "outbound_ip_zones must contain 1-3 valid zones from [\"1\", \"2\", \"3\"]."
  }
}

variable "rbac_cluster_admin_principal_ids" {
  description = "Entra object IDs (users, groups, or service principals) granted Azure Kubernetes Service RBAC Cluster Admin on the cluster resource group."
  type        = set(string)

  validation {
    condition     = length(var.rbac_cluster_admin_principal_ids) > 0
    error_message = "At least one cluster admin principal ID is required because local accounts are disabled."
  }

  validation {
    condition     = alltrue([for id in var.rbac_cluster_admin_principal_ids : can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", id))])
    error_message = "Each cluster admin principal ID must be an Entra object ID (UUID), not a UPN or app client ID."
  }
}

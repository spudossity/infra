variable "name" {
  description = "Name of the container registry (globally unique)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{5,50}$", var.name))
    error_message = "Name must be 5-50 lowercase alphanumeric characters."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group that contains the container registry."
  type        = string

  validation {
    condition     = trimspace(var.resource_group_name) != ""
    error_message = "Resource group name must be a non-empty string."
  }
}

variable "location" {
  description = "Azure region for the container registry."
  type        = string

  validation {
    condition     = trimspace(var.location) != ""
    error_message = "Location must be a non-empty string."
  }
}

variable "environment" {
  description = "Deployment environment. One of shared, dev, staging, prod."
  type        = string

  validation {
    condition     = contains(["shared", "dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of shared, dev, staging, prod."
  }
}

variable "sku" {
  description = "SKU of the container registry."
  type        = string
  default     = "Basic"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku)
    error_message = "SKU must be one of Basic, Standard, Premium."
  }
}

variable "admin_enabled" {
  description = "Enable the admin user. Keep false; consumers should pull via managed identity."
  type        = bool
  default     = false
}

variable "public_network_access_enabled" {
  description = "Allow public network access to the registry."
  type        = bool
  default     = true
}

variable "data_importer_principal_ids" {
  description = "Object IDs of principals granted Container Registry Data Importer and Data Reader on the registry."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for id in var.data_importer_principal_ids : can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", id))])
    error_message = "data_importer_principal_ids must contain only principal object IDs in UUID format."
  }
}

variable "tags" {
  description = "Additional tags merged onto the container registry."
  type        = map(string)
  default     = {}
}

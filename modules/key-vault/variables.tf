variable "name" {
  description = "Name of the Key Vault. 3-24 lowercase alphanumeric/hyphen characters, starting with a letter, ending alphanumeric, no consecutive hyphens."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}[a-z0-9]$", var.name)) && !strcontains(var.name, "--")
    error_message = "Key Vault name must be 3-24 lowercase alphanumeric/hyphen characters, start with a letter, end alphanumeric, and not contain consecutive hyphens."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group containing the Key Vault."
  type        = string

  validation {
    condition     = trimspace(var.resource_group_name) != ""
    error_message = "Resource group name must be a non-empty string."
  }
}

variable "location" {
  description = "Azure region for the Key Vault."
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

variable "sku_name" {
  description = "Key Vault SKU."
  type        = string
  default     = "standard"

  validation {
    condition     = contains(["standard", "premium"], var.sku_name)
    error_message = "SKU must be standard or premium."
  }
}

variable "soft_delete_retention_days" {
  description = "Days soft-deleted vaults and secrets are retained."
  type        = number
  default     = 90

  validation {
    condition     = var.soft_delete_retention_days >= 7 && var.soft_delete_retention_days <= 90 && floor(var.soft_delete_retention_days) == var.soft_delete_retention_days
    error_message = "soft_delete_retention_days must be a whole number between 7 and 90."
  }
}

variable "purge_protection_enabled" {
  description = "Prevent purging soft-deleted vaults and secrets before retention ends."
  type        = bool
  default     = true
}

variable "public_network_access_enabled" {
  description = "Allow public network access to the Key Vault."
  type        = bool
  default     = true
}

variable "secrets_officer_principal_ids" {
  description = "Object IDs of principals granted Key Vault Secrets Officer on the vault."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for id in var.secrets_officer_principal_ids : can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", id))])
    error_message = "secrets_officer_principal_ids must contain only principal object IDs in UUID format."
  }
}

variable "secrets_user_principal_ids" {
  description = "Object IDs of principals granted Key Vault Secrets User on the vault."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for id in var.secrets_user_principal_ids : can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", id))])
    error_message = "secrets_user_principal_ids must contain only principal object IDs in UUID format."
  }
}

variable "tags" {
  description = "Additional tags merged onto the Key Vault."
  type        = map(string)
  default     = {}
}

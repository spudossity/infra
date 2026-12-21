variable "name" {
  description = "Name of the resource group."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9._()-]{1,90}$", var.name)) && !endswith(var.name, ".")
    error_message = "Name must be 1-90 characters from [a-zA-Z0-9._()-] and must not end with a period."
  }
}

variable "location" {
  description = "Azure region for the resource group."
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

variable "tags" {
  description = "Additional tags merged onto the resource group."
  type        = map(string)
  default     = {}
}

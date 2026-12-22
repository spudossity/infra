variable "name" {
  description = "Name of the user-assigned managed identity."
  type        = string

  validation {
    condition     = trimspace(var.name) != ""
    error_message = "Name must be a non-empty string."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group containing the managed identity."
  type        = string

  validation {
    condition     = trimspace(var.resource_group_name) != ""
    error_message = "Resource group name must be a non-empty string."
  }
}

variable "location" {
  description = "Azure region for the managed identity."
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

variable "oidc_issuer_url" {
  description = "OIDC issuer URL of the AKS cluster."
  type        = string

  validation {
    condition     = startswith(var.oidc_issuer_url, "https://")
    error_message = "oidc_issuer_url must start with https://."
  }
}

variable "service_account_namespace" {
  description = "Kubernetes namespace of the ServiceAccount allowed to use the identity. Required unless federated_subject is set."
  type        = string
  default     = null

  validation {
    condition     = var.service_account_namespace == null ? true : can(regex("^[a-z0-9]([-a-z0-9]{0,61}[a-z0-9])?$", var.service_account_namespace))
    error_message = "service_account_namespace must be a DNS-1123 label."
  }
}

variable "service_account_name" {
  description = "Name of the Kubernetes ServiceAccount allowed to use the identity. Required unless federated_subject is set."
  type        = string
  default     = null

  validation {
    condition     = var.service_account_name == null ? true : can(regex("^[a-z0-9]([-a-z0-9]{0,61}[a-z0-9])?$", var.service_account_name))
    error_message = "service_account_name must be a DNS-1123 label."
  }
}

variable "federated_subject" {
  description = "Explicit federated credential subject, for non-Kubernetes issuers such as GitHub Actions (repo:<owner>/<repo>:environment:<env>). When null, the subject is system:serviceaccount:<namespace>:<name>."
  type        = string
  default     = null

  validation {
    condition     = var.federated_subject == null ? true : trimspace(var.federated_subject) != ""
    error_message = "federated_subject must be null or a non-empty string."
  }

  validation {
    condition     = var.federated_subject != null || (var.service_account_namespace != null && var.service_account_name != null)
    error_message = "Set either federated_subject, or both service_account_namespace and service_account_name."
  }

  validation {
    condition     = var.federated_subject == null || (var.service_account_namespace == null && var.service_account_name == null)
    error_message = "federated_subject cannot be combined with service_account_namespace or service_account_name."
  }
}

variable "federated_credential_name" {
  description = "Name of the federated identity credential."
  type        = string
  default     = "aks-workload-identity"

  validation {
    condition     = trimspace(var.federated_credential_name) != ""
    error_message = "federated_credential_name must be a non-empty string."
  }
}

variable "role_assignments" {
  description = "Role assignments granted to the identity, keyed by a static name."
  type = map(object({
    scope                = string
    role_definition_name = string
  }))
  default = {}
}

variable "tags" {
  description = "Additional tags merged onto the managed identity."
  type        = map(string)
  default     = {}
}

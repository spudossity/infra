variable "key_vault_id" {
  description = "Resource ID of the Key Vault that stores the agent-chat secrets."
  type        = string

  validation {
    condition     = can(regex("/providers/Microsoft.KeyVault/vaults/[^/]+$", var.key_vault_id))
    error_message = "key_vault_id must be a Key Vault resource ID."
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

variable "tags" {
  description = "Tags applied to the secrets. Must not contain secret values."
  type        = map(string)
  default     = {}
}

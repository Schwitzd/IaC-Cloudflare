variable "infisical_host" {
  description = "The Infisical host URL"
  type        = string
  default     = "https://eu.infisical.com"
}

variable "infisical_workspace_id" {
  description = "The Infisical project (workspace) ID holding the Cloudflare secrets"
  type        = string
}

variable "infisical_env_slug" {
  description = "The Infisical environment slug to read secrets from"
  type        = string
  default     = "prod"
}

variable "infisical_vps_project_id" {
  description = "The Infisical project (workspace) ID of the VPS project, where the CNPG R2 credentials are written"
  type        = string
}

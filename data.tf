data "infisical_secrets" "cloudflare_account" {
  workspace_id = var.infisical_workspace_id
  env_slug     = var.infisical_env_slug
  folder_path  = "/Account"
}

data "infisical_secrets" "cloudflare_dns" {
  workspace_id = var.infisical_workspace_id
  env_slug     = var.infisical_env_slug
  folder_path  = "/DNS"
}

data "infisical_secrets" "cloudflare_tunnels" {
  workspace_id = var.infisical_workspace_id
  env_slug     = var.infisical_env_slug
  folder_path  = "/Tunnels"
}

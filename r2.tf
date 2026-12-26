resource "cloudflare_r2_bucket" "storage" {
  account_id    = local.account_id
  name          = "schwitzd-storage"
  location      = "weur"
  storage_class = "Standard"
}

# S3-compatible credentials for the CNPG barman-cloud backups (GitOps-VPS, cnpg-cluster).
# R2 S3 access key id = token id, secret access key = sha256(token value).
data "cloudflare_account_api_token_permission_groups_list" "r2_item_write" {
  account_id = local.account_id
  name       = "Workers R2 Storage Bucket Item Write"
}

resource "cloudflare_account_token" "cnpg_backup" {
  account_id = local.account_id
  name       = "cnpg-backup-r2"

  policies = [{
    effect = "allow"
    permission_groups = [{
      id = data.cloudflare_account_api_token_permission_groups_list.r2_item_write.result[0].id
    }]
    resources = jsonencode({
      "com.cloudflare.edge.r2.bucket.${local.account_id}_default_${cloudflare_r2_bucket.storage.name}" = "*"
    })
  }]
}

resource "infisical_secret_folder" "cnpg" {
  project_id       = var.infisical_vps_project_id
  environment_slug = var.infisical_env_slug
  name             = "cnpg"
  folder_path      = "/"
}

resource "infisical_secret_folder" "cnpg_r2" {
  project_id       = var.infisical_vps_project_id
  environment_slug = var.infisical_env_slug
  name             = "r2"
  folder_path      = infisical_secret_folder.cnpg.path
}

resource "infisical_secret" "cnpg_r2_access_key_id" {
  workspace_id = var.infisical_vps_project_id
  env_slug     = var.infisical_env_slug
  folder_path  = infisical_secret_folder.cnpg_r2.path
  name         = "access_key_id"
  value        = cloudflare_account_token.cnpg_backup.id
}

resource "infisical_secret" "cnpg_r2_secret_access_key" {
  workspace_id = var.infisical_vps_project_id
  env_slug     = var.infisical_env_slug
  folder_path  = infisical_secret_folder.cnpg_r2.path
  name         = "secret_access_key"
  value        = sha256(cloudflare_account_token.cnpg_backup.value)
}

output "r2_endpoint" {
  description = "S3 endpoint for the R2 bucket (set as endpointURL in GitOps-VPS cnpg-cluster)"
  value       = "https://${local.account_id}.r2.cloudflarestorage.com"
  sensitive   = true
}

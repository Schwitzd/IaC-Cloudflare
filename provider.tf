terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
    vault = {
      source  = "hashicorp/vault"
      version = "~> 4.3"
    }
  }
}

provider "cloudflare" {
  api_token = local.cloudflare_api
}

provider "vault" {
  address          = var.vault_url
  token            = var.vault_token
  skip_child_token = true
}

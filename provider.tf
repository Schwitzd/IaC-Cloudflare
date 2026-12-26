terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
    infisical = {
      source  = "infisical/infisical"
      version = "~> 0.20"
    }
  }
}

provider "cloudflare" {
  api_token = local.cloudflare_api
}

# Auth comes from the INFISICAL_TOKEN env var (set from `infisical login`; see CLAUDE.md).
provider "infisical" {
  host = var.infisical_host
}

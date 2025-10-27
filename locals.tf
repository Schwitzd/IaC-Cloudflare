locals {
    cloudflare_api = data.vault_generic_secret.cloudflare_account.data["api_token"]
    zone_id_schwitzd_me = data.vault_generic_secret.cloudflare_dns.data["zone_id_schwitzd_me"]
    dns_records = yamldecode(file("${path.module}/_dns_records.yaml"))["dns_records"]
}
data "vault_generic_secret" "cloudflare_account" {
  path = "${var.vault_name}/Account"
}

data "vault_generic_secret" "cloudflare_dns" {
  path = "${var.vault_name}/DNS"
}
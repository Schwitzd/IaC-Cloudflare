resource "cloudflare_zero_trust_tunnel_cloudflared" "home" {
  account_id    = local.account_id
  name          = "home"
  config_src    = "cloudflare"
  tunnel_secret = base64encode(local.home_tunnel)
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "home" {
  account_id = local.account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.home.id

  config = {
    ingress = local.home_tunnel_ingress
  }
}

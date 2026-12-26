locals {
  cloudflare_api      = data.infisical_secrets.cloudflare_account.secrets["api_token"].value
  account_id          = data.infisical_secrets.cloudflare_account.secrets["id"].value
  zone_id_schwitzd_me = data.infisical_secrets.cloudflare_dns.secrets["zone_id_schwitzd_me"].value
  home_tunnel         = data.infisical_secrets.cloudflare_tunnels.secrets["home"].value
  home_tunnel_ingress = [
    {
      hostname = "cicd.schwitzd.me"
      service  = "https://cicd.home.schwitzd.me"
      origin_request = {
        http_host_header = "cicd.home.schwitzd.me"
      }
    },
    {
      hostname = "ha.schwitzd.me"
      service  = "https://ha.home.schwitzd.me"
      origin_request = {
        http_host_header = "ha.home.schwitzd.me"
      }
    },
    {
      hostname = "notifications.schwitzd.me"
      service  = "https://notifications.home.schwitzd.me"
      origin_request = {
        http_host_header = "notifications.home.schwitzd.me"
      }
    },
    {
      service = "http_status:404"
    }
  ]
  dns_records = concat(
    yamldecode(file("${path.module}/_dns_records.yaml"))["dns_records"],
    [
      {
        key     = "cname_cicd_tunnel"
        name    = "cicd"
        type    = "CNAME"
        content = "${cloudflare_zero_trust_tunnel_cloudflared.home.id}.cfargotunnel.com"
        proxied = true
        ttl     = 1
      },
      {
        key     = "cname_ha_tunnel"
        name    = "ha"
        type    = "CNAME"
        content = "${cloudflare_zero_trust_tunnel_cloudflared.home.id}.cfargotunnel.com"
        proxied = true
        ttl     = 1
      },
      {
        key     = "cname_notifications_tunnel"
        name    = "notifications"
        type    = "CNAME"
        content = "${cloudflare_zero_trust_tunnel_cloudflared.home.id}.cfargotunnel.com"
        proxied = true
        ttl     = 1
      }
    ]
  )
}
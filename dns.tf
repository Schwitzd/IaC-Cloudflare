resource "cloudflare_dns_record" "records" {
  for_each = {
    for r in local.dns_records :
    r.key => r
  }

  zone_id  = nonsensitive(local.zone_id_schwitzd_me)
  name     = each.value.name
  type     = each.value.type
  content  = try(each.value.content, null)
  ttl      = try(each.value.ttl, 1)
  proxied  = try(each.value.proxied, false)
  priority = try(each.value.priority, null)
  comment  = try(each.value.comment, null)
  tags     = try(each.value.tags, [])
  data     = try(each.value.data, null)

  settings = try(each.value.settings, {
    flatten_cname = null
    ipv4_only     = null
    ipv6_only     = null
  })
}
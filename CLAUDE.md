# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository purpose

This repo stores Terraform (OpenTofu) IaC that manages the `schwitzd.me` Cloudflare account: DNS records and Cloudflare Zero Trust tunnels. It has no application code — every file is `.tf`/`.tfvars`/`.yaml` configuration.

## Architecture

- **Secrets never live in this repo.** All credentials (Cloudflare API token, account ID, zone ID, tunnel secrets) are pulled at plan/apply time from Infisical via the `infisical_secrets` data sources in `data.tf`, then exposed as `local.*` values in `locals.tf`. `provider.tf` wires the `cloudflare` provider to `local.cloudflare_api` and the `infisical` provider to `var.infisical_host`, authenticated by the `INFISICAL_TOKEN` env var (a user-session token from `infisical login`; no client secret is stored anywhere).
- **Infisical layout**: secrets are read from three folders in project `var.infisical_workspace_id`, environment `var.infisical_env_slug`: `/Account` (`api_token`, `id`), `/DNS` (`zone_id_schwitzd_me`), `/Tunnels` (per-tunnel secrets, e.g. `home`).
- **DNS records** (`dns.tf`) are generated from a single `for_each` over `local.dns_records`, a list built in `locals.tf` by concatenating:
  1. records decoded from `_dns_records.yaml` (gitignored — contains real DNS data, edit it directly to add/change records), and
  2. computed records that depend on other resources (e.g. the tunnel CNAME, which references `cloudflare_zero_trust_tunnel_cloudflared.home.id`).
  Each record is a map with `key` (used as the `for_each` key), `name`, `type`, and optional `content`, `ttl`, `proxied`, `priority`, `comment`, `tags`, `data`, `settings` — all pulled via `try()` with sensible defaults in the resource block. To add a DNS record, add an entry to `_dns_records.yaml` rather than editing `dns.tf`.
- **Cloudflare Tunnels** (`tunnel.tf`) define a `cloudflare_zero_trust_tunnel_cloudflared` (config managed remotely via `config_src = "cloudflare"`) plus a `cloudflare_zero_trust_tunnel_cloudflared_config` whose `ingress` rules live in `local.home_tunnel_ingress` (`locals.tf`). Ingress rules are ordered, catch-all-last hostname routing (the final entry must stay `service = "http_status:404"`).
- **`iac_vault/`** is a legacy, independent Terraform root that provisioned the old HashiCorp Vault setup. The main root no longer uses Vault; it is kept only until it is deleted.

## Commands

Run from the repo root for the Cloudflare/DNS/tunnel config. It is a standard Terraform/OpenTofu root (the lock file targets `registry.opentofu.org`, so prefer the `tofu` CLI if available; `terraform` works identically otherwise).

```bash
infisical login                                   # once, interactive
tofu init
tofu plan  -var-file=variables.tfvars
tofu apply -var-file=variables.tfvars
```

The Infisical provider reads its token from the `INFISICAL_TOKEN` env var. On the maintainer's machine a fish function wrapping `tofu` sets it from `infisical user get token --plain` whenever the directory declares `provider "infisical"`. If it is not set, export it manually first: `export INFISICAL_TOKEN=$(infisical user get token --plain)`.

`infisical_workspace_id` (not secret) must be set, e.g. in `variables.tfvars` or via `-var`.

There are no build, lint, or test targets in this repo; validate changes with `tofu validate` and `tofu plan`.

## Working with `_dns_records.yaml`

This file is gitignored (contains live DNS data) but required for `tofu plan`/`apply` to succeed — it must exist locally even though it's untracked. Each entry needs a unique `key` (used as the resource's `for_each` map key); reusing or renaming a `key` will cause Terraform to destroy/recreate that DNS record.

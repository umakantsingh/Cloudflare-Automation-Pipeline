###############################################################################
# Root Module — Cloudflare Terraform Pipeline Orchestrator
# Repository: cloudflare-terraform-pipeline
# Domain:     umakant.us
# Account:    umakants.mail@gmail.com
###############################################################################

# ─────────────────────────────────────────────────────────────────────────────
# Data Sources — Fetch existing Cloudflare zone info
# ─────────────────────────────────────────────────────────────────────────────

data "cloudflare_zone" "main" {
  zone_id = var.cloudflare_zone_id
}

data "cloudflare_accounts" "main" {
  name = "umakant"
}

# ─────────────────────────────────────────────────────────────────────────────
# Module: DNS Records & Zone Settings
# ─────────────────────────────────────────────────────────────────────────────

module "dns" {
  source = "./modules/dns"
  count  = var.enable_dns ? 1 : 0

  zone_id     = var.cloudflare_zone_id
  domain      = var.domain
  environment = var.environment
  dns_records = var.dns_records
}

# ─────────────────────────────────────────────────────────────────────────────
# Module: SSL/TLS Configuration
# ─────────────────────────────────────────────────────────────────────────────

module "ssl" {
  source = "./modules/ssl"
  count  = var.enable_ssl ? 1 : 0

  zone_id         = var.cloudflare_zone_id
  domain          = var.domain
  ssl_mode        = var.ssl_mode
  min_tls_version = var.min_tls_version
}

# ─────────────────────────────────────────────────────────────────────────────
# Module: Firewall Rules
# ─────────────────────────────────────────────────────────────────────────────

module "firewall" {
  source = "./modules/firewall"
  count  = var.enable_firewall ? 1 : 0

  zone_id           = var.cloudflare_zone_id
  domain            = var.domain
  environment       = var.environment
  blocked_countries = var.blocked_countries
  allowed_ips       = var.allowed_ips
}

# ─────────────────────────────────────────────────────────────────────────────
# Module: WAF (Web Application Firewall)
# ─────────────────────────────────────────────────────────────────────────────

module "waf" {
  source = "./modules/waf"
  count  = var.enable_waf ? 1 : 0

  zone_id     = var.cloudflare_zone_id
  domain      = var.domain
  environment = var.environment
}

# ─────────────────────────────────────────────────────────────────────────────
# Module: Page Rules
# ─────────────────────────────────────────────────────────────────────────────

module "page_rules" {
  source = "./modules/page-rules"
  count  = var.enable_page_rules ? 1 : 0

  zone_id     = var.cloudflare_zone_id
  domain      = var.domain
  environment = var.environment
}

# ─────────────────────────────────────────────────────────────────────────────
# Module: Workers (Edge Compute)
# ─────────────────────────────────────────────────────────────────────────────

module "workers" {
  source = "./modules/workers"
  count  = var.enable_workers ? 1 : 0

  account_id  = var.cloudflare_account_id
  zone_id     = var.cloudflare_zone_id
  domain      = var.domain
  environment = var.environment
}

# ─────────────────────────────────────────────────────────────────────────────
# Module: Zero Trust (Tunnels, Gateway, Device Posture)
# ─────────────────────────────────────────────────────────────────────────────

module "zero_trust" {
  source = "./modules/zero-trust"
  count  = var.enable_zero_trust ? 1 : 0

  account_id    = var.cloudflare_account_id
  zone_id       = var.cloudflare_zone_id
  domain        = var.domain
  environment   = var.environment
  tunnel_name   = var.tunnel_name
  tunnel_secret = var.tunnel_secret
  admin_email   = var.admin_email
}

# ─────────────────────────────────────────────────────────────────────────────
# Module: Load Balancer
# ─────────────────────────────────────────────────────────────────────────────

module "load_balancer" {
  source = "./modules/load-balancer"
  count  = var.enable_load_balancer ? 1 : 0

  zone_id     = var.cloudflare_zone_id
  domain      = var.domain
  environment = var.environment
}

# ─────────────────────────────────────────────────────────────────────────────
# Module: Rate Limiting
# ─────────────────────────────────────────────────────────────────────────────

module "rate_limiting" {
  source = "./modules/rate-limiting"
  count  = var.enable_rate_limiting ? 1 : 0

  zone_id              = var.cloudflare_zone_id
  domain               = var.domain
  rate_limit_threshold = var.rate_limit_threshold
  rate_limit_period    = var.rate_limit_period
}

# ─────────────────────────────────────────────────────────────────────────────
# Module: Cloudflare Access (Application-level Zero Trust)
# ─────────────────────────────────────────────────────────────────────────────

module "access" {
  source = "./modules/access"
  count  = var.enable_access ? 1 : 0

  account_id  = var.cloudflare_account_id
  zone_id     = var.cloudflare_zone_id
  domain      = var.domain
  admin_email = var.admin_email
}

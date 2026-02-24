###############################################################################
# Module: DNS — DNS Records & Zone Settings
# Domain: umakant.us
###############################################################################

# ─────────────────────────────────────────────────────────────────────────────
# Zone Settings — Security & Performance defaults
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_zone_settings_override" "settings" {
  zone_id = var.zone_id

  settings {
    # Security
    security_level       = "medium"
    browser_check        = "on"
    challenge_ttl        = 1800
    privacy_pass         = "on"
    security_header {
      enabled            = true
      include_subdomains = true
      max_age            = 31536000
      nosniff            = true
      preload            = true
    }

    # Performance
    minify {
      css  = "on"
      js   = "on"
      html = "on"
    }
    brotli             = "on"
    early_hints        = "on"
    http3              = "on"
    zero_rtt           = "on"
    websockets         = "on"

    # Caching
    browser_cache_ttl  = 14400
    cache_level        = "aggressive"
    always_online      = "on"

    # SSL (basic — detailed in SSL module)
    always_use_https   = "on"
    automatic_https_rewrites = "on"
    opportunistic_encryption = "on"

    # Network
    ipv6                = "on"
    http2               = "on"
    pseudo_ipv4         = "off"
    ip_geolocation      = "on"
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# DNS Records — Dynamic creation from variable list
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_record" "records" {
  for_each = { for idx, record in var.dns_records : "${record.type}-${record.name}" => record }

  zone_id = var.zone_id
  name    = each.value.name
  type    = each.value.type
  content = each.value.value
  ttl     = each.value.proxied ? 1 : each.value.ttl
  proxied = each.value.type == "MX" || each.value.type == "TXT" || each.value.type == "SRV" ? false : each.value.proxied

  lifecycle {
    create_before_destroy = true
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# DNSSEC — Enable DNSSEC for the zone
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_zone_dnssec" "dnssec" {
  zone_id = var.zone_id
}

# ─────────────────────────────────────────────────────────────────────────────
# SPF, DKIM, DMARC — Email authentication records
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_record" "spf" {
  zone_id = var.zone_id
  name    = var.domain
  type    = "TXT"
  content = "v=spf1 include:_spf.google.com ~all"
  ttl     = 3600
  proxied = false
}

resource "cloudflare_record" "dmarc" {
  zone_id = var.zone_id
  name    = "_dmarc"
  type    = "TXT"
  content = "v=DMARC1; p=quarantine; rua=mailto:${var.admin_email_dmarc}; ruf=mailto:${var.admin_email_dmarc}; fo=1"
  ttl     = 3600
  proxied = false
}

# Google Workspace MX Records (if using Gmail)
resource "cloudflare_record" "mx_google_1" {
  count = var.enable_google_mx ? 1 : 0

  zone_id  = var.zone_id
  name     = var.domain
  type     = "MX"
  content  = "aspmx.l.google.com"
  priority = 1
  ttl      = 3600
  proxied  = false
}

resource "cloudflare_record" "mx_google_2" {
  count = var.enable_google_mx ? 1 : 0

  zone_id  = var.zone_id
  name     = var.domain
  type     = "MX"
  content  = "alt1.aspmx.l.google.com"
  priority = 5
  ttl      = 3600
  proxied  = false
}

resource "cloudflare_record" "mx_google_3" {
  count = var.enable_google_mx ? 1 : 0

  zone_id  = var.zone_id
  name     = var.domain
  type     = "MX"
  content  = "alt2.aspmx.l.google.com"
  priority = 5
  ttl      = 3600
  proxied  = false
}

###############################################################################
# Module: Page Rules — URL-based Settings & Redirects
# Domain: umakant.us
###############################################################################

# ─────────────────────────────────────────────────────────────────────────────
# Page Rule 1: Force HTTPS on all pages
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_page_rule" "https_redirect" {
  zone_id  = var.zone_id
  target   = "http://*${var.domain}/*"
  priority = 1

  actions {
    always_use_https = true
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# Page Rule 2: WWW to root redirect
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_page_rule" "www_redirect" {
  zone_id  = var.zone_id
  target   = "www.${var.domain}/*"
  priority = 2

  actions {
    forwarding_url {
      url         = "https://${var.domain}/$1"
      status_code = 301
    }
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# Page Rule 3: Cache everything on static assets path
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_page_rule" "cache_static" {
  zone_id  = var.zone_id
  target   = "${var.domain}/static/*"
  priority = 3

  actions {
    cache_level       = "cache_everything"
    browser_cache_ttl = 86400   # 24 hours
    edge_cache_ttl    = 604800  # 7 days
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# Page Rule 4: Bypass cache for API
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_page_rule" "api_bypass_cache" {
  zone_id  = var.zone_id
  target   = "api.${var.domain}/*"
  priority = 4

  actions {
    cache_level          = "bypass"
    disable_performance  = true
    browser_cache_ttl    = 0
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# Page Rule 5: Security for admin area
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_page_rule" "admin_security" {
  zone_id  = var.zone_id
  target   = "${var.domain}/admin/*"
  priority = 5

  actions {
    security_level = "high"
    cache_level    = "bypass"
    ssl            = "strict"
  }
}

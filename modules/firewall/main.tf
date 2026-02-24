###############################################################################
# Module: Firewall — Rules, IP Access, Bot Management
# Domain: umakant.us
###############################################################################

# ─────────────────────────────────────────────────────────────────────────────
# Firewall Rule: Block Bad Bots & Known Threats
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_ruleset" "firewall_custom" {
  zone_id     = var.zone_id
  name        = "${var.environment}-custom-firewall-rules"
  description = "Custom firewall rules for ${var.domain} (${var.environment})"
  kind        = "zone"
  phase       = "http_request_firewall_custom"

  # Rule 1: Block known bad bots
  rules {
    action      = "block"
    expression  = "(cf.client.bot) or (cf.threat_score gt 14)"
    description = "Block known bad bots and high-threat requests"
    enabled     = true
  }

  # Rule 2: Block requests from specific countries
  dynamic "rules" {
    for_each = length(var.blocked_countries) > 0 ? [1] : []
    content {
      action      = "block"
      expression  = "(ip.geoip.country in {${join(" ", [for c in var.blocked_countries : "\"${c}\""])}})"
      description = "Block requests from restricted countries"
      enabled     = true
    }
  }

  # Rule 3: Challenge suspicious requests to admin paths
  rules {
    action      = "managed_challenge"
    expression  = "(http.request.uri.path contains \"/admin\") or (http.request.uri.path contains \"/wp-admin\") or (http.request.uri.path contains \"/wp-login\")"
    description = "Challenge requests to admin endpoints"
    enabled     = true
  }

  # Rule 4: Block requests with no User-Agent
  rules {
    action      = "block"
    expression  = "(http.user_agent eq \"\")"
    description = "Block requests with empty user agent"
    enabled     = true
  }

  # Rule 5: Protect API endpoints
  rules {
    action      = "managed_challenge"
    expression  = "(http.request.uri.path contains \"/api/\" and not http.request.method in {\"GET\" \"POST\" \"PUT\" \"DELETE\" \"PATCH\"})"
    description = "Challenge non-standard HTTP methods on API"
    enabled     = true
  }

  # Rule 6: Block common vulnerability scanners
  rules {
    action      = "block"
    expression  = "(http.user_agent contains \"sqlmap\") or (http.user_agent contains \"nikto\") or (http.user_agent contains \"nmap\") or (http.user_agent contains \"masscan\")"
    description = "Block known vulnerability scanners"
    enabled     = true
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# IP Access Rules — Allow/Block specific IPs
# ─────────────────────────────────────────────────────────────────────────────

# Allowlist — Always allow these IPs (e.g., office, VPN, monitoring)
resource "cloudflare_ip_list" "allowlist" {
  account_id  = var.account_id
  name        = "${var.environment}_allowlist"
  description = "Allowed IPs for ${var.domain} (${var.environment})"
  kind        = "ip"

  dynamic "item" {
    for_each = var.allowed_ips
    content {
      value {
        ip = item.value
      }
      comment = "Allowed IP - ${var.environment}"
    }
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# Bot Management (requires Cloudflare Pro or above)
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_bot_management" "bot_mgmt" {
  count   = var.enable_bot_management ? 1 : 0
  zone_id = var.zone_id

  enable_js            = true
  fight_mode           = true
  optimize_wordpress   = false
  suppress_session_score = false
}

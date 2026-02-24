###############################################################################
# Module: WAF — Web Application Firewall Managed Rulesets
# Domain: umakant.us
###############################################################################

# ─────────────────────────────────────────────────────────────────────────────
# Cloudflare Managed Ruleset — OWASP Core Rule Set
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_ruleset" "waf_managed" {
  zone_id     = var.zone_id
  name        = "${var.environment}-waf-managed-rules"
  description = "WAF managed rulesets for ${var.domain}"
  kind        = "zone"
  phase       = "http_request_firewall_managed"

  # Cloudflare Managed Ruleset (includes OWASP)
  rules {
    action = "execute"
    action_parameters {
      id = "efb7b8c949ac4650a09736fc376e9aee"  # Cloudflare Managed Ruleset
      overrides {
        action = "block"

        # Override specific categories
        categories {
          category = "wordpress"
          action   = var.enable_wordpress_rules ? "block" : "disabled"
        }
        categories {
          category = "joomla"
          action   = "disabled"
        }
      }
    }
    expression  = "true"
    description = "Execute Cloudflare Managed Ruleset"
    enabled     = true
  }

  # OWASP Core Rule Set
  rules {
    action = "execute"
    action_parameters {
      id = "4814384a9e5d4991b9815dcfc25d2f1f"  # OWASP Core Ruleset
      overrides {
        # Set paranoia level via score threshold
        # Low: 60+, Medium: 40+, High: 25+
        action = var.environment == "prod" ? "block" : "log"
      }
    }
    expression  = "true"
    description = "Execute OWASP Core Rule Set"
    enabled     = true
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# Custom WAF Rules — Application-specific protections
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_ruleset" "waf_custom" {
  zone_id     = var.zone_id
  name        = "${var.environment}-waf-custom-rules"
  description = "Custom WAF rules for ${var.domain}"
  kind        = "zone"
  phase       = "http_request_firewall_custom"

  # Block SQL injection patterns
  rules {
    action      = "block"
    expression  = "(http.request.uri.query contains \"UNION SELECT\") or (http.request.uri.query contains \"OR 1=1\") or (http.request.uri.query contains \"DROP TABLE\")"
    description = "Block common SQL injection patterns"
    enabled     = true
  }

  # Block XSS patterns
  rules {
    action      = "block"
    expression  = "(http.request.uri contains \"<script\") or (http.request.uri contains \"javascript:\")"
    description = "Block XSS attack patterns"
    enabled     = true
  }

  # Block path traversal
  rules {
    action      = "block"
    expression  = "(http.request.uri contains \"../\") or (http.request.uri contains \"..\\\\\")"
    description = "Block directory traversal attempts"
    enabled     = true
  }
}

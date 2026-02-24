###############################################################################
# Module: Rate Limiting — DDoS Protection & Abuse Prevention
# Domain: umakant.us
###############################################################################

# ─────────────────────────────────────────────────────────────────────────────
# Rate Limiting Ruleset — Advanced Rate Limiting (new API)
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_ruleset" "rate_limiting" {
  zone_id     = var.zone_id
  name        = "Rate Limiting Rules"
  description = "Rate limiting rules for ${var.domain}"
  kind        = "zone"
  phase       = "http_ratelimit"

  # Rule 1: General rate limit — protect against volumetric attacks
  rules {
    action = "block"
    action_parameters {
      response {
        status_code  = 429
        content      = "{\"error\": \"Rate limit exceeded. Please try again later.\"}"
        content_type = "application/json"
      }
    }
    ratelimit {
      characteristics     = ["cf.colo.id", "ip.src"]
      period              = var.rate_limit_period
      requests_per_period = var.rate_limit_threshold
      mitigation_timeout  = 600
    }
    expression  = "true"
    description = "General rate limiting (${var.rate_limit_threshold} req/${var.rate_limit_period}s)"
    enabled     = true
  }

  # Rule 2: Strict rate limit on authentication endpoints
  rules {
    action = "block"
    action_parameters {
      response {
        status_code  = 429
        content      = "{\"error\": \"Too many login attempts. Account temporarily locked.\"}"
        content_type = "application/json"
      }
    }
    ratelimit {
      characteristics     = ["ip.src"]
      period              = 300  # 5 minutes
      requests_per_period = 10   # Max 10 login attempts per 5 min
      mitigation_timeout  = 900  # Block for 15 minutes
    }
    expression  = "(http.request.uri.path contains \"/login\" or http.request.uri.path contains \"/auth\" or http.request.uri.path contains \"/signin\") and http.request.method eq \"POST\""
    description = "Strict rate limit on login/auth endpoints"
    enabled     = true
  }

  # Rule 3: API rate limiting
  rules {
    action = "block"
    action_parameters {
      response {
        status_code  = 429
        content      = "{\"error\": \"API rate limit exceeded.\", \"retry_after\": 60}"
        content_type = "application/json"
      }
    }
    ratelimit {
      characteristics     = ["ip.src", "http.request.headers[\"authorization\"]"]
      period              = 60
      requests_per_period = 200
      mitigation_timeout  = 120
    }
    expression  = "(http.host eq \"api.${var.domain}\")"
    description = "API endpoint rate limiting (200 req/min)"
    enabled     = true
  }

  # Rule 4: Contact form / signup abuse prevention
  rules {
    action = "managed_challenge"
    ratelimit {
      characteristics     = ["ip.src"]
      period              = 3600  # 1 hour
      requests_per_period = 5     # Max 5 form submissions per hour
      mitigation_timeout  = 3600
    }
    expression  = "(http.request.uri.path contains \"/contact\" or http.request.uri.path contains \"/signup\" or http.request.uri.path contains \"/register\") and http.request.method eq \"POST\""
    description = "Prevent form submission abuse"
    enabled     = true
  }
}

###############################################################################
# Module: Workers — Edge Compute Scripts & Routes
# Domain: umakant.us
###############################################################################

# ─────────────────────────────────────────────────────────────────────────────
# Worker Script: Security Headers
# Adds security headers to all responses
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_workers_script" "security_headers" {
  account_id = var.account_id
  name       = "${var.environment}-security-headers"
  content    = file("${path.module}/scripts/security-headers.js")
  module     = true

  plain_text_binding {
    name = "ENVIRONMENT"
    text = var.environment
  }
}

# Route: Apply security headers worker to all requests
resource "cloudflare_workers_route" "security_headers_route" {
  zone_id     = var.zone_id
  pattern     = "${var.domain}/*"
  script_name = cloudflare_workers_script.security_headers.name
}

# ─────────────────────────────────────────────────────────────────────────────
# Worker Script: Redirect Handler
# Handles custom redirects and URL rewrites at the edge
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_workers_script" "redirect_handler" {
  account_id = var.account_id
  name       = "${var.environment}-redirect-handler"
  content    = file("${path.module}/scripts/redirect-handler.js")
  module     = true
}

# ─────────────────────────────────────────────────────────────────────────────
# Worker KV Namespace — Key-Value storage for workers
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_workers_kv_namespace" "config" {
  account_id = var.account_id
  title      = "${var.environment}-config-kv"
}

# Store configuration in KV
resource "cloudflare_workers_kv" "maintenance_mode" {
  account_id   = var.account_id
  namespace_id = cloudflare_workers_kv_namespace.config.id
  key_name     = "maintenance_mode"
  value        = "false"
}

# ─────────────────────────────────────────────────────────────────────────────
# Cron Trigger — Scheduled worker execution
# ─────────────────────────────────────────────────────────────────────────────

# resource "cloudflare_workers_cron_trigger" "health_check" {
#   account_id  = var.account_id
#   script_name = cloudflare_workers_script.security_headers.name
#   schedules   = ["*/5 * * * *"]  # Every 5 minutes
# }

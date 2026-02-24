###############################################################################
# Module: Access — Cloudflare Access Applications & Policies
# Domain: umakant.us
###############################################################################

# ─────────────────────────────────────────────────────────────────────────────
# Access Application: Admin Dashboard
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_zero_trust_access_application" "admin" {
  zone_id                   = var.zone_id
  name                      = "Admin Dashboard"
  domain                    = "admin.${var.domain}"
  type                      = "self_hosted"
  session_duration          = "24h"
  auto_redirect_to_identity = true

  cors_headers {
    allowed_methods   = ["GET", "POST", "PUT", "DELETE"]
    allowed_origins   = ["https://${var.domain}"]
    allow_credentials = true
    max_age           = 86400
  }
}

# Access Policy: Allow admin email
resource "cloudflare_zero_trust_access_policy" "admin_policy" {
  application_id = cloudflare_zero_trust_access_application.admin.id
  zone_id        = var.zone_id
  name           = "Admin Access"
  precedence     = 1
  decision       = "allow"

  include {
    email = [var.admin_email]
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# Access Application: Staging Environment
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_zero_trust_access_application" "staging" {
  zone_id                   = var.zone_id
  name                      = "Staging Environment"
  domain                    = "staging.${var.domain}"
  type                      = "self_hosted"
  session_duration          = "12h"
  auto_redirect_to_identity = true
}

resource "cloudflare_zero_trust_access_policy" "staging_policy" {
  application_id = cloudflare_zero_trust_access_application.staging.id
  zone_id        = var.zone_id
  name           = "Staging Access"
  precedence     = 1
  decision       = "allow"

  include {
    email_domain = [var.domain]
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# Access Application: Internal API Docs
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_zero_trust_access_application" "api_docs" {
  zone_id                   = var.zone_id
  name                      = "API Documentation"
  domain                    = "docs.${var.domain}"
  type                      = "self_hosted"
  session_duration          = "720h"  # 30 days
  auto_redirect_to_identity = true
}

resource "cloudflare_zero_trust_access_policy" "api_docs_policy" {
  application_id = cloudflare_zero_trust_access_application.api_docs.id
  zone_id        = var.zone_id
  name           = "Docs Access"
  precedence     = 1
  decision       = "allow"

  include {
    email = [var.admin_email]
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# Identity Provider — One-Time Pin (email-based, free tier)
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_zero_trust_access_identity_provider" "otp" {
  account_id = var.account_id
  name       = "Email OTP"
  type       = "onetimepin"
}

# ─────────────────────────────────────────────────────────────────────────────
# Service Token — For API/machine access
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_zero_trust_access_service_token" "ci_cd" {
  account_id = var.account_id
  name       = "CI/CD Pipeline Token"
  duration   = "8760h"  # 1 year
}

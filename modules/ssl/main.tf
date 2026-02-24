###############################################################################
# Module: SSL/TLS — Certificates & Encryption Settings
# Domain: umakant.us
###############################################################################

# ─────────────────────────────────────────────────────────────────────────────
# SSL/TLS Mode Configuration
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_zone_settings_override" "ssl" {
  zone_id = var.zone_id

  settings {
    ssl                      = var.ssl_mode
    min_tls_version          = var.min_tls_version
    tls_1_3                  = "zrt"      # 0-RTT enabled
    always_use_https         = "on"
    automatic_https_rewrites = "on"
    opportunistic_encryption = "on"

    # HSTS (HTTP Strict Transport Security)
    security_header {
      enabled            = true
      include_subdomains = true
      max_age            = 31536000       # 1 year
      nosniff            = true
      preload            = true
    }
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# Origin CA Certificate — Free Cloudflare-signed certificate for your origin
# Valid for 15 years, trusted by Cloudflare edge only (Full Strict mode)
# ─────────────────────────────────────────────────────────────────────────────

resource "tls_private_key" "origin" {
  count     = var.create_origin_cert ? 1 : 0
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "cloudflare_origin_ca_certificate" "origin_cert" {
  count              = var.create_origin_cert ? 1 : 0
  csr                = tls_private_key.origin[0].public_key_pem
  hostnames          = [var.domain, "*.${var.domain}"]
  request_type       = "origin-rsa"
  requested_validity = 5475  # 15 years
}

# ─────────────────────────────────────────────────────────────────────────────
# Certificate Pack — Advanced Certificate Manager (if on Business/Enterprise)
# ─────────────────────────────────────────────────────────────────────────────

# Uncomment if you have Advanced Certificate Manager
# resource "cloudflare_certificate_pack" "advanced" {
#   zone_id               = var.zone_id
#   type                  = "advanced"
#   hosts                 = [var.domain, "*.${var.domain}"]
#   validation_method     = "txt"
#   validity_days         = 365
#   certificate_authority = "lets_encrypt"
#   cloudflare_branding   = false
# }

# ─────────────────────────────────────────────────────────────────────────────
# Authenticated Origin Pulls — mTLS between Cloudflare and origin
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_authenticated_origin_pulls" "aop" {
  count   = var.enable_authenticated_origin_pulls ? 1 : 0
  zone_id = var.zone_id
  enabled = true
}

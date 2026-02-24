###############################################################################
# Module: Zero Trust — Tunnels, Gateway, Device Posture
# Domain: umakant.us
#
# This module deploys Cloudflare Zero Trust components:
#   - Cloudflare Tunnel (replaces VPN)
#   - Gateway DNS filtering
#   - Gateway HTTP policies
#   - Device posture checks
#   - Split tunnel configuration
###############################################################################

# ─────────────────────────────────────────────────────────────────────────────
# Cloudflare Tunnel — Secure connection from origin to Cloudflare edge
# ─────────────────────────────────────────────────────────────────────────────

resource "random_id" "tunnel_secret" {
  byte_length = 32
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "main" {
  account_id = var.account_id
  name       = var.tunnel_name
  secret     = var.tunnel_secret != "" ? var.tunnel_secret : random_id.tunnel_secret.b64_std
}

# Tunnel DNS Route — Map subdomain to tunnel
resource "cloudflare_zero_trust_tunnel_cloudflared_config" "main" {
  account_id = var.account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.main.id

  config {
    # Route 1: Main application
    ingress_rule {
      hostname = var.domain
      service  = "http://localhost:8080"
      origin_request {
        connect_timeout = "30s"
        no_tls_verify   = false
      }
    }

    # Route 2: API subdomain
    ingress_rule {
      hostname = "api.${var.domain}"
      service  = "http://localhost:3000"
    }

    # Route 3: Internal dashboard
    ingress_rule {
      hostname = "dashboard.${var.domain}"
      service  = "http://localhost:3001"
      origin_request {
        no_tls_verify = false
      }
    }

    # Route 4: SSH access (browser-rendered)
    ingress_rule {
      hostname = "ssh.${var.domain}"
      service  = "ssh://localhost:22"
    }

    # Catch-all (required) — returns 404 for unmatched hostnames
    ingress_rule {
      service = "http_status:404"
    }
  }
}

# DNS records pointing to the tunnel
resource "cloudflare_record" "tunnel_root" {
  zone_id = var.zone_id
  name    = var.domain
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.main.id}.cfargotunnel.com"
  proxied = true
}

resource "cloudflare_record" "tunnel_api" {
  zone_id = var.zone_id
  name    = "api"
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.main.id}.cfargotunnel.com"
  proxied = true
}

resource "cloudflare_record" "tunnel_dashboard" {
  zone_id = var.zone_id
  name    = "dashboard"
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.main.id}.cfargotunnel.com"
  proxied = true
}

# ─────────────────────────────────────────────────────────────────────────────
# Gateway — DNS Filtering Policies
# ─────────────────────────────────────────────────────────────────────────────

# Gateway DNS Policy: Block malware and phishing domains
resource "cloudflare_zero_trust_gateway_policy" "block_malware" {
  account_id  = var.account_id
  name        = "${var.environment}-block-malware-phishing"
  description = "Block known malware and phishing domains"
  precedence  = 1
  action      = "block"
  enabled     = true
  filters     = ["dns"]

  rule_settings {
    block_page_enabled  = true
    block_page_reason   = "This domain has been blocked by your organization's security policy."
  }

  traffic = "any(dns.security_category[*] in {80 83 84 85 86 68})"
}

# Gateway DNS Policy: Block adult content
resource "cloudflare_zero_trust_gateway_policy" "block_adult" {
  account_id  = var.account_id
  name        = "${var.environment}-block-adult-content"
  description = "Block adult and inappropriate content"
  precedence  = 2
  action      = "block"
  enabled     = true
  filters     = ["dns"]

  traffic = "any(dns.content_category[*] in {4 17 18 19 20 21})"
}

# Gateway HTTP Policy: Block file uploads to unauthorized sites
resource "cloudflare_zero_trust_gateway_policy" "block_uploads" {
  account_id  = var.account_id
  name        = "${var.environment}-block-unauthorized-uploads"
  description = "Block file uploads to non-approved cloud storage"
  precedence  = 3
  action      = "block"
  enabled     = true
  filters     = ["http"]

  traffic = "http.request.method == \"POST\" and any(http.conn.dst_ip[*] in $unauthorized_upload_sites)"
}

# ─────────────────────────────────────────────────────────────────────────────
# Device Posture — Require security baseline on endpoints
# ─────────────────────────────────────────────────────────────────────────────

# Check: OS version minimum
resource "cloudflare_zero_trust_device_posture_rule" "os_version" {
  account_id  = var.account_id
  name        = "Minimum OS Version"
  type        = "os_version"
  description = "Require minimum OS version for access"

  input {
    version  = "14.0.0"
    operator = ">="
    os_distro_name = "macOS"
  }

  match {
    platform = "mac"
  }
}

# Check: Disk encryption enabled
resource "cloudflare_zero_trust_device_posture_rule" "disk_encryption" {
  account_id  = var.account_id
  name        = "Disk Encryption Required"
  type        = "disk_encryption"
  description = "Require disk encryption (FileVault/BitLocker)"

  input {
    require_all = true
  }
}

# Check: Firewall enabled
resource "cloudflare_zero_trust_device_posture_rule" "firewall" {
  account_id  = var.account_id
  name        = "Firewall Enabled"
  type        = "firewall"
  description = "Require firewall to be enabled"

  input {
    enabled = true
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# Split Tunnel Configuration
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_zero_trust_split_tunnel" "exclude_local" {
  account_id = var.account_id
  mode       = "exclude"

  tunnels {
    address     = "10.0.0.0/8"
    description = "Local network - RFC1918"
  }
  tunnels {
    address     = "172.16.0.0/12"
    description = "Local network - RFC1918"
  }
  tunnels {
    address     = "192.168.0.0/16"
    description = "Local network - RFC1918"
  }
}

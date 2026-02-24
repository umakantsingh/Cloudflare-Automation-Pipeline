###############################################################################
# Global Outputs
# Repository: cloudflare-terraform-pipeline
# Domain:     umakant.us
###############################################################################

# ─────────────────────────────────────────────────────────────────────────────
# Zone Information
# ─────────────────────────────────────────────────────────────────────────────

output "zone_id" {
  description = "Cloudflare Zone ID"
  value       = var.cloudflare_zone_id
}

output "zone_name" {
  description = "Zone domain name"
  value       = data.cloudflare_zone.main.name
}

output "zone_status" {
  description = "Zone activation status"
  value       = data.cloudflare_zone.main.status
}

# ─────────────────────────────────────────────────────────────────────────────
# DNS Outputs
# ─────────────────────────────────────────────────────────────────────────────

output "dns_records" {
  description = "Created DNS records"
  value       = var.enable_dns ? module.dns[0].records : {}
}

# ─────────────────────────────────────────────────────────────────────────────
# SSL/TLS Outputs
# ─────────────────────────────────────────────────────────────────────────────

output "ssl_mode" {
  description = "Current SSL/TLS encryption mode"
  value       = var.enable_ssl ? module.ssl[0].ssl_mode : "not managed"
}

# ─────────────────────────────────────────────────────────────────────────────
# Zero Trust Outputs
# ─────────────────────────────────────────────────────────────────────────────

output "tunnel_id" {
  description = "Cloudflare Tunnel ID (if enabled)"
  value       = var.enable_zero_trust ? module.zero_trust[0].tunnel_id : "not enabled"
}

output "tunnel_cname" {
  description = "Tunnel CNAME for DNS routing"
  value       = var.enable_zero_trust ? module.zero_trust[0].tunnel_cname : "not enabled"
}

# ─────────────────────────────────────────────────────────────────────────────
# Summary
# ─────────────────────────────────────────────────────────────────────────────

output "deployment_summary" {
  description = "Summary of what was deployed"
  value = {
    domain      = var.domain
    environment = var.environment
    modules_enabled = {
      dns           = var.enable_dns
      ssl           = var.enable_ssl
      firewall      = var.enable_firewall
      waf           = var.enable_waf
      page_rules    = var.enable_page_rules
      workers       = var.enable_workers
      zero_trust    = var.enable_zero_trust
      load_balancer = var.enable_load_balancer
      rate_limiting = var.enable_rate_limiting
      access        = var.enable_access
    }
  }
}

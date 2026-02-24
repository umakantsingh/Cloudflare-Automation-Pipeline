###############################################################################
# Global Input Variables
# Repository: cloudflare-terraform-pipeline
# Domain:     umakant.us
###############################################################################

# ─────────────────────────────────────────────────────────────────────────────
# Cloudflare Authentication
# ─────────────────────────────────────────────────────────────────────────────

variable "cloudflare_api_token" {
  description = "Cloudflare API Token (preferred over Global API Key)"
  type        = string
  sensitive   = true
}

variable "cloudflare_account_id" {
  description = "Cloudflare Account ID (found in dashboard → Overview → right sidebar)"
  type        = string
}

variable "cloudflare_zone_id" {
  description = "Cloudflare Zone ID for umakant.us"
  type        = string
}

# ─────────────────────────────────────────────────────────────────────────────
# Domain & Environment
# ─────────────────────────────────────────────────────────────────────────────

variable "domain" {
  description = "Primary domain managed by this pipeline"
  type        = string
  default     = "umakant.us"
}

variable "environment" {
  description = "Deployment environment (dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "admin_email" {
  description = "Administrator email for notifications and ownership"
  type        = string
  default     = "umakants.mail@gmail.com"
}

# ─────────────────────────────────────────────────────────────────────────────
# AWS (for remote state backend)
# ─────────────────────────────────────────────────────────────────────────────

variable "aws_region" {
  description = "AWS region for S3 state backend"
  type        = string
  default     = "us-east-1"
}

# ─────────────────────────────────────────────────────────────────────────────
# Module Toggles — enable/disable individual modules
# ─────────────────────────────────────────────────────────────────────────────

variable "enable_dns" {
  description = "Enable DNS module"
  type        = bool
  default     = true
}

variable "enable_ssl" {
  description = "Enable SSL/TLS module"
  type        = bool
  default     = true
}

variable "enable_firewall" {
  description = "Enable Firewall rules module"
  type        = bool
  default     = true
}

variable "enable_waf" {
  description = "Enable WAF managed rulesets module"
  type        = bool
  default     = true
}

variable "enable_page_rules" {
  description = "Enable Page Rules module"
  type        = bool
  default     = true
}

variable "enable_workers" {
  description = "Enable Workers module"
  type        = bool
  default     = false
}

variable "enable_zero_trust" {
  description = "Enable Zero Trust (tunnels, gateway) module"
  type        = bool
  default     = false
}

variable "enable_load_balancer" {
  description = "Enable Load Balancer module"
  type        = bool
  default     = false
}

variable "enable_rate_limiting" {
  description = "Enable Rate Limiting module"
  type        = bool
  default     = true
}

variable "enable_access" {
  description = "Enable Cloudflare Access module"
  type        = bool
  default     = false
}

# ─────────────────────────────────────────────────────────────────────────────
# DNS Configuration
# ─────────────────────────────────────────────────────────────────────────────

variable "dns_records" {
  description = "Map of DNS records to create"
  type = list(object({
    name    = string
    type    = string
    value   = string
    ttl     = optional(number, 1) # 1 = automatic
    proxied = optional(bool, true)
  }))
  default = []
}

# ─────────────────────────────────────────────────────────────────────────────
# SSL/TLS Configuration
# ─────────────────────────────────────────────────────────────────────────────

variable "ssl_mode" {
  description = "SSL/TLS encryption mode (off, flexible, full, strict)"
  type        = string
  default     = "strict"

  validation {
    condition     = contains(["off", "flexible", "full", "strict"], var.ssl_mode)
    error_message = "SSL mode must be: off, flexible, full, or strict."
  }
}

variable "min_tls_version" {
  description = "Minimum TLS version (1.0, 1.1, 1.2, 1.3)"
  type        = string
  default     = "1.2"
}

# ─────────────────────────────────────────────────────────────────────────────
# Firewall Configuration
# ─────────────────────────────────────────────────────────────────────────────

variable "blocked_countries" {
  description = "List of country codes to block (ISO 3166-1 alpha-2)"
  type        = list(string)
  default     = []
}

variable "allowed_ips" {
  description = "List of IP addresses/CIDRs to always allow"
  type        = list(string)
  default     = []
}

# ─────────────────────────────────────────────────────────────────────────────
# Rate Limiting Configuration
# ─────────────────────────────────────────────────────────────────────────────

variable "rate_limit_threshold" {
  description = "Number of requests per period before rate limiting kicks in"
  type        = number
  default     = 100
}

variable "rate_limit_period" {
  description = "Time period in seconds for rate limit threshold"
  type        = number
  default     = 60
}

# ─────────────────────────────────────────────────────────────────────────────
# Zero Trust Configuration
# ─────────────────────────────────────────────────────────────────────────────

variable "tunnel_name" {
  description = "Name for the Cloudflare Tunnel"
  type        = string
  default     = "umakant-us-tunnel"
}

variable "tunnel_secret" {
  description = "Secret for the Cloudflare Tunnel (base64 encoded)"
  type        = string
  sensitive   = true
  default     = ""
}

# ─────────────────────────────────────────────────────────────────────────────
# Tags & Metadata
# ─────────────────────────────────────────────────────────────────────────────

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default = {
    Project   = "cloudflare-terraform-pipeline"
    ManagedBy = "terraform"
  }
}

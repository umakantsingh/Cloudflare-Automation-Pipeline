###############################################################################
# Environment: DEV — Development Configuration
# Domain: dev.umakant.us / umakant.us (dev subdomains)
###############################################################################

terraform {
  required_version = ">= 1.6.0"
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 4.48.0"
    }
  }

  backend "s3" {
    bucket         = "umakant-us-terraform-state"
    key            = "cloudflare/dev/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
  }
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

# ─── Load Root Modules ───────────────────────────────────────────────────────

module "dns" {
  source  = "../../modules/dns"
  zone_id = var.cloudflare_zone_id
  domain  = var.domain
  environment = "dev"
  dns_records = var.dns_records
}

module "ssl" {
  source          = "../../modules/ssl"
  zone_id         = var.cloudflare_zone_id
  domain          = var.domain
  ssl_mode        = "full"  # Full (not strict) for dev
  min_tls_version = "1.2"
}

module "firewall" {
  source            = "../../modules/firewall"
  zone_id           = var.cloudflare_zone_id
  domain            = var.domain
  environment       = "dev"
  blocked_countries = []  # No geo-blocking in dev
  allowed_ips       = var.allowed_ips
}

module "rate_limiting" {
  source               = "../../modules/rate-limiting"
  zone_id              = var.cloudflare_zone_id
  domain               = var.domain
  rate_limit_threshold = 500  # Higher threshold for dev
  rate_limit_period    = 60
}

# ─── Variables ────────────────────────────────────────────────────────────────

variable "cloudflare_api_token" { type = string; sensitive = true }
variable "cloudflare_zone_id" { type = string }
variable "domain" { type = string }
variable "dns_records" {
  type = list(object({
    name    = string
    type    = string
    value   = string
    ttl     = optional(number, 1)
    proxied = optional(bool, true)
  }))
  default = []
}
variable "allowed_ips" { type = list(string); default = [] }

# ─── Outputs ──────────────────────────────────────────────────────────────────

output "environment" { value = "dev" }
output "dns_records" { value = module.dns.records }
output "ssl_mode" { value = module.ssl.ssl_mode }

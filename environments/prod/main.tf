###############################################################################
# Environment: PRODUCTION — Full deployment for umakant.us
###############################################################################

terraform {
  required_version = ">= 1.6.0"
  required_providers {
    cloudflare = { source = "cloudflare/cloudflare"; version = "~> 4.48.0" }
  }
  backend "s3" {
    bucket = "umakant-us-terraform-state"
    key    = "cloudflare/prod/terraform.tfstate"
    region = "us-east-1"; encrypt = true; dynamodb_table = "terraform-state-lock"
  }
}

provider "cloudflare" { api_token = var.cloudflare_api_token }

# ─── All Modules Enabled for Production ──────────────────────────────────────

module "dns" {
  source = "../../modules/dns"; zone_id = var.cloudflare_zone_id
  domain = var.domain; environment = "prod"; dns_records = var.dns_records
}

module "ssl" {
  source = "../../modules/ssl"; zone_id = var.cloudflare_zone_id
  domain = var.domain; ssl_mode = "strict"; min_tls_version = "1.2"
}

module "firewall" {
  source = "../../modules/firewall"; zone_id = var.cloudflare_zone_id
  domain = var.domain; environment = "prod"
  blocked_countries = var.blocked_countries; allowed_ips = var.allowed_ips
}

module "waf" {
  source = "../../modules/waf"; zone_id = var.cloudflare_zone_id
  domain = var.domain; environment = "prod"
}

module "page_rules" {
  source = "../../modules/page-rules"; zone_id = var.cloudflare_zone_id
  domain = var.domain; environment = "prod"
}

module "rate_limiting" {
  source = "../../modules/rate-limiting"; zone_id = var.cloudflare_zone_id
  domain = var.domain; rate_limit_threshold = 100; rate_limit_period = 60
}

variable "cloudflare_api_token" { type = string; sensitive = true }
variable "cloudflare_account_id" { type = string; default = "" }
variable "cloudflare_zone_id" { type = string }
variable "domain" { type = string }
variable "dns_records" {
  type = list(object({ name = string; type = string; value = string; ttl = optional(number, 1); proxied = optional(bool, true) }))
  default = []
}
variable "blocked_countries" { type = list(string); default = [] }
variable "allowed_ips" { type = list(string); default = [] }

output "environment" { value = "prod" }
output "dns_records" { value = module.dns.records }
output "ssl_mode" { value = module.ssl.ssl_mode }

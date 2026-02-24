variable "zone_id" {
  description = "Cloudflare Zone ID"
  type        = string
}

variable "domain" {
  description = "Domain name"
  type        = string
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
}

variable "dns_records" {
  description = "List of DNS records to create"
  type = list(object({
    name    = string
    type    = string
    value   = string
    ttl     = optional(number, 1)
    proxied = optional(bool, true)
  }))
  default = []
}

variable "admin_email_dmarc" {
  description = "Email for DMARC reports"
  type        = string
  default     = "umakants.mail@gmail.com"
}

variable "enable_google_mx" {
  description = "Enable Google Workspace MX records"
  type        = bool
  default     = true
}

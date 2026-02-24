###############################################################################
# DEV Environment Variables
# Domain: umakant.us (dev subdomains)
#
# NOTE: Replace placeholder values with actual Cloudflare credentials
###############################################################################

cloudflare_api_token = "REPLACE_WITH_YOUR_API_TOKEN"
cloudflare_zone_id   = "REPLACE_WITH_YOUR_ZONE_ID"
domain               = "umakant.us"

dns_records = [
  {
    name    = "dev"
    type    = "CNAME"
    value   = "umakant.us"
    proxied = true
  },
  {
    name    = "dev-api"
    type    = "CNAME"
    value   = "umakant.us"
    proxied = true
  }
]

allowed_ips = []  # Add your dev machine IPs here

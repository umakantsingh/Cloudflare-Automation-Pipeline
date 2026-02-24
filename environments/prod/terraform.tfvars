cloudflare_api_token  = "REPLACE_WITH_YOUR_API_TOKEN"
cloudflare_account_id = "REPLACE_WITH_YOUR_ACCOUNT_ID"
cloudflare_zone_id    = "REPLACE_WITH_YOUR_ZONE_ID"
domain                = "umakant.us"

dns_records = [
  { name = "umakant.us"; type = "A"; value = "192.0.2.1"; proxied = true },
  { name = "www"; type = "CNAME"; value = "umakant.us"; proxied = true },
  { name = "api"; type = "A"; value = "192.0.2.2"; proxied = true },
  { name = "blog"; type = "CNAME"; value = "umakant.us"; proxied = true }
]

blocked_countries = ["CN", "RU", "KP"]
allowed_ips       = []  # Add your office/VPN IPs

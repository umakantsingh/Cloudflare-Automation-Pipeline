cloudflare_api_token = "REPLACE_WITH_YOUR_API_TOKEN"
cloudflare_zone_id   = "REPLACE_WITH_YOUR_ZONE_ID"
domain               = "umakant.us"

dns_records = [
  { name = "staging"; type = "CNAME"; value = "umakant.us"; proxied = true },
  { name = "staging-api"; type = "CNAME"; value = "umakant.us"; proxied = true }
]

blocked_countries = ["KP"]
allowed_ips       = []

output "records" {
  description = "Map of created DNS records"
  value = {
    for key, record in cloudflare_record.records :
    key => {
      id       = record.id
      name     = record.name
      type     = record.type
      content  = record.content
      proxied  = record.proxied
      hostname = record.hostname
    }
  }
}

output "dnssec_status" {
  description = "DNSSEC activation status"
  value       = cloudflare_zone_dnssec.dnssec.status
}

output "nameservers" {
  description = "Zone nameservers"
  value       = "Check Cloudflare dashboard for NS records"
}

output "firewall_ruleset_id" {
  description = "Custom firewall ruleset ID"
  value       = cloudflare_ruleset.firewall_custom.id
}

output "rules_count" {
  description = "Number of firewall rules deployed"
  value       = length(cloudflare_ruleset.firewall_custom.rules)
}

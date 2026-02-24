output "managed_ruleset_id" {
  value = cloudflare_ruleset.waf_managed.id
}
output "custom_ruleset_id" {
  value = cloudflare_ruleset.waf_custom.id
}

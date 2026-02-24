output "rate_limit_ruleset_id" { value = cloudflare_ruleset.rate_limiting.id }
output "rules_deployed" { value = length(cloudflare_ruleset.rate_limiting.rules) }

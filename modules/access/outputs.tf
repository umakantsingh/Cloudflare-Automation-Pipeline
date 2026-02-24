output "admin_app_id" { value = cloudflare_zero_trust_access_application.admin.id }
output "staging_app_id" { value = cloudflare_zero_trust_access_application.staging.id }
output "service_token_id" { value = cloudflare_zero_trust_access_service_token.ci_cd.id }
output "service_token_secret" { value = cloudflare_zero_trust_access_service_token.ci_cd.client_secret; sensitive = true }

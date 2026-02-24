output "page_rule_ids" {
  value = {
    https_redirect = cloudflare_page_rule.https_redirect.id
    www_redirect   = cloudflare_page_rule.www_redirect.id
    cache_static   = cloudflare_page_rule.cache_static.id
    api_bypass     = cloudflare_page_rule.api_bypass_cache.id
    admin_security = cloudflare_page_rule.admin_security.id
  }
}

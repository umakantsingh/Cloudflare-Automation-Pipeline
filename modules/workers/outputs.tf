output "security_headers_script" {
  value = cloudflare_workers_script.security_headers.name
}
output "kv_namespace_id" {
  value = cloudflare_workers_kv_namespace.config.id
}

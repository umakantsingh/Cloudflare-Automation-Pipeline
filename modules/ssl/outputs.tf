output "ssl_mode" {
  description = "Current SSL/TLS mode"
  value       = var.ssl_mode
}

output "origin_cert_id" {
  description = "Origin CA certificate ID"
  value       = var.create_origin_cert ? cloudflare_origin_ca_certificate.origin_cert[0].id : "not created"
}

output "origin_cert_expires" {
  description = "Origin CA certificate expiration"
  value       = var.create_origin_cert ? cloudflare_origin_ca_certificate.origin_cert[0].expires_on : "n/a"
}

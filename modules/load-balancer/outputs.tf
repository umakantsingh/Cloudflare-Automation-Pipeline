output "lb_id" { value = cloudflare_load_balancer.main.id }
output "lb_hostname" { value = cloudflare_load_balancer.main.name }
output "primary_pool_id" { value = cloudflare_load_balancer_pool.primary.id }
output "failover_pool_id" { value = cloudflare_load_balancer_pool.failover.id }

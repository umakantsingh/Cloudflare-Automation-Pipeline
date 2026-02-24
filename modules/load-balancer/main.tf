###############################################################################
# Module: Load Balancer — Origin Pools, Health Checks, Geo Steering
# Domain: umakant.us
###############################################################################

# ─────────────────────────────────────────────────────────────────────────────
# Health Check — Monitor origin server availability
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_healthcheck" "primary" {
  zone_id     = var.zone_id
  name        = "${var.environment}-primary-health"
  description = "Health check for primary origin"
  address     = var.domain
  type        = "HTTPS"
  port        = 443
  method      = "GET"
  path        = "/health"
  interval    = 60
  retries     = 2
  timeout     = 5
  consecutive_successes = 2
  consecutive_fails     = 3

  header {
    header = "Host"
    values = [var.domain]
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# Load Balancer Pool — Primary origins
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_load_balancer_pool" "primary" {
  account_id         = var.account_id
  name               = "${var.environment}-primary-pool"
  description        = "Primary origin pool for ${var.domain}"
  minimum_origins    = 1
  notification_email = var.admin_email

  origins {
    name    = "origin-us-east-1"
    address = var.primary_origin_ip
    enabled = true
    weight  = 1.0

    header {
      header = "Host"
      values = [var.domain]
    }
  }

  origin_steering {
    policy = "random"
  }
}

resource "cloudflare_load_balancer_pool" "failover" {
  account_id         = var.account_id
  name               = "${var.environment}-failover-pool"
  description        = "Failover origin pool for ${var.domain}"
  minimum_origins    = 1
  notification_email = var.admin_email

  origins {
    name    = "origin-us-west-2"
    address = var.failover_origin_ip
    enabled = true
    weight  = 1.0

    header {
      header = "Host"
      values = [var.domain]
    }
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# Load Balancer — Distributes traffic across pools
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_load_balancer" "main" {
  zone_id          = var.zone_id
  name             = "lb.${var.domain}"
  fallback_pool_id = cloudflare_load_balancer_pool.failover.id
  default_pool_ids = [cloudflare_load_balancer_pool.primary.id]
  proxied          = true
  ttl              = 30
  steering_policy  = "geo"

  # Geo-steering: Route traffic to nearest pool
  pop_pools {
    pop      = "IAD"  # Washington Dulles
    pool_ids = [cloudflare_load_balancer_pool.primary.id]
  }

  pop_pools {
    pop      = "LAX"  # Los Angeles
    pool_ids = [cloudflare_load_balancer_pool.failover.id]
  }

  session_affinity       = "cookie"
  session_affinity_ttl   = 1800

  session_affinity_attributes {
    samesite = "Lax"
    secure   = "Always"
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# Load Balancer Monitor — Custom health monitor
# ─────────────────────────────────────────────────────────────────────────────

resource "cloudflare_load_balancer_monitor" "https" {
  account_id     = var.account_id
  type           = "https"
  description    = "HTTPS health monitor"
  method         = "GET"
  path           = "/health"
  port           = 443
  interval       = 60
  retries        = 2
  timeout        = 5
  expected_codes = "200"
  follow_redirects = true
  allow_insecure   = false

  header {
    header = "Host"
    values = [var.domain]
  }
}

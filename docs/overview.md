# 📐 Overview

## Architecture & Design Decisions

### Why Terraform for Cloudflare?

- **Version-controlled infrastructure** — every change is tracked in Git
- **Multi-environment parity** — dev/staging/prod from the same codebase
- **Drift detection** — catch manual dashboard changes automatically
- **Modular design** — enable/disable features with a single toggle
- **CI/CD integration** — automated plan → review → apply workflow

### Module Architecture

Each module is self-contained with its own variables, outputs, and resources:

```
modules/
├── dns/            # Zone settings, DNS records, DNSSEC, email auth
├── ssl/            # TLS mode, origin certificates, HSTS, mTLS
├── firewall/       # Custom rules, IP lists, bot management
├── waf/            # OWASP rules, managed rulesets, custom WAF
├── page-rules/     # URL redirects, cache rules, security per-path
├── workers/        # Edge compute, KV storage, cron triggers
├── zero-trust/     # Tunnels, gateway DNS/HTTP, device posture
├── load-balancer/  # Pools, health checks, geo-steering
├── rate-limiting/  # Volumetric protection, login protection, API limits
└── access/         # Access apps, policies, identity providers
```

### State Management

Remote state in S3 with DynamoDB locking:
- State encryption at rest (S3 SSE)
- State locking prevents concurrent modifications
- Versioned bucket enables state recovery
- Separate state file per environment

### Security Principles

1. **API tokens over global keys** — scoped permissions per zone
2. **No secrets in code** — all credentials via environment variables or CI secrets
3. **Least privilege** — each module only gets the variables it needs
4. **Encryption everywhere** — TLS 1.2+, HSTS, DNSSEC enabled by default
5. **Defense in depth** — WAF + Firewall + Rate Limiting + Bot Management

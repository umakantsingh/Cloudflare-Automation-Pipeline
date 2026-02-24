# ☁️ Cloudflare Infrastructure as Code (IaC) — Terraform Automation Pipeline

> **Production-ready automated deployment of Cloudflare services using Terraform + CI/CD**

[![Terraform](https://img.shields.io/badge/Terraform-v1.6+-purple.svg)](https://www.terraform.io/)
[![Cloudflare](https://img.shields.io/badge/Cloudflare-Provider_v4+-orange.svg)](https://registry.terraform.io/providers/cloudflare/cloudflare/latest)
[![CI/CD](https://img.shields.io/badge/CI%2FCD-GitHub_Actions-blue.svg)](https://github.com/features/actions)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Modules](#modules)
- [CI/CD Pipelines](#cicd-pipelines)
- [Environments](#environments)
- [Testing Strategy](#testing-strategy)
- [System Requirements](#system-requirements)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [Usage Guide](#usage-guide)

---

## Overview

This repository provides a **modular, multi-environment Terraform pipeline** for deploying and managing Cloudflare services across your entire domain infrastructure.

| Module | Description | Cloudflare Feature |
|--------|-------------|--------------------|
| **DNS** | DNS records, DNSSEC, zone settings | Zone Management |
| **SSL/TLS** | Certificates, encryption modes, edge certs | SSL/TLS |
| **Firewall** | IP access rules, firewall rules, filter expressions | Firewall Rules |
| **WAF** | Web Application Firewall rulesets (OWASP, custom) | WAF Managed Rules |
| **Page Rules** | URL forwarding, caching, security per-path | Page Rules |
| **Workers** | Edge compute, KV storage, cron triggers | Cloudflare Workers |
| **Zero Trust** | Access policies, tunnels, gateway rules | Cloudflare Zero Trust |
| **Load Balancer** | Origin pools, health checks, geo-steering | Load Balancing |
| **Rate Limiting** | Threshold rules, DDoS mitigation rules | Rate Limiting |
| **Access** | Access applications, identity providers, policies | Cloudflare Access |

**Domain:** `umakant.us`
**Account Admin:** `umakants.mail@gmail.com`

---

## Architecture

```
┌──────────────────────────────────────────────────────────────────────┐
│                     GitHub Actions CI/CD Pipeline                     │
│                                                                      │
│  ┌───────────┐   ┌───────────┐   ┌───────────┐   ┌───────────┐     │
│  │  1. Lint   │──▶│  2. Plan  │──▶│ 3. Apply  │──▶│ 4. Verify │     │
│  │  Validate  │   │  (Review) │   │ (Deploy)  │   │  (Test)   │     │
│  └───────────┘   └───────────┘   └───────────┘   └───────────┘     │
│    fmt, tflint    plan output     manual approve   smoke tests       │
└──────────────────────────────────────────────────────────────────────┘
                              │
               ┌──────────────┼──────────────┐
               ▼              ▼              ▼
        ┌────────────┐ ┌────────────┐ ┌────────────┐
        │    DEV     │ │  STAGING   │ │    PROD    │
        │ env/dev/   │ │ env/staging│ │  env/prod/ │
        │            │ │            │ │            │
        │ umakant.us │ │ umakant.us │ │ umakant.us │
        │ (dev subs) │ │ (stg subs) │ │ (root +all)│
        └────────────┘ └────────────┘ └────────────┘
               │              │              │
    ┌──────────┴──────────────┴──────────────┴──────────┐
    │              Cloudflare Terraform Modules           │
    │                                                     │
    │  ┌─────┐ ┌─────┐ ┌─────┐ ┌─────────┐ ┌────────┐  │
    │  │ DNS │ │ SSL │ │ WAF │ │ Workers │ │Zero    │  │
    │  │     │ │ TLS │ │     │ │         │ │Trust   │  │
    │  └─────┘ └─────┘ └─────┘ └─────────┘ └────────┘  │
    │  ┌─────┐ ┌─────┐ ┌─────┐ ┌─────────┐ ┌────────┐  │
    │  │ FW  │ │ LB  │ │Page │ │  Rate   │ │Access  │  │
    │  │Rules│ │     │ │Rules│ │  Limit  │ │        │  │
    │  └─────┘ └─────┘ └─────┘ └─────────┘ └────────┘  │
    └─────────────────────────────────────────────────────┘
                              │
                    ┌─────────┴─────────┐
                    ▼                   ▼
            ┌──────────────┐  ┌──────────────┐
            │  Cloudflare  │  │  Terraform   │
            │  API (v4)    │  │  State (S3)  │
            └──────────────┘  └──────────────┘
```

---

## Project Structure

```
cloudflare-terraform-pipeline/
│
├── README.md                            # This file — project overview
├── main.tf                              # Root module — orchestrates all modules
├── variables.tf                         # Global input variables
├── outputs.tf                           # Global outputs
├── providers.tf                         # Provider configuration (Cloudflare)
├── versions.tf                          # Terraform & provider version locks
├── backend.tf                           # Remote state backend (S3/GCS)
├── terraform.tfvars.example             # Example variable values
├── .gitignore                           # Git ignore rules
├── .editorconfig                        # Editor config for consistency
├── Makefile                             # Developer shortcuts
│
├── modules/                             # Reusable Terraform modules
│   ├── dns/                             # DNS records & zone config
│   ├── ssl/                             # SSL/TLS certificates & settings
│   ├── firewall/                        # Firewall rules & IP access
│   ├── waf/                             # WAF managed rulesets
│   ├── page-rules/                      # Page rules & URL forwarding
│   ├── workers/                         # Workers scripts & routes
│   ├── zero-trust/                      # Zero Trust (tunnels, gateway)
│   ├── load-balancer/                   # Load balancer & health checks
│   ├── rate-limiting/                   # Rate limiting rules
│   └── access/                          # Access apps & policies
│
├── environments/                        # Per-environment configurations
│   ├── dev/
│   │   ├── main.tf
│   │   ├── terraform.tfvars
│   │   └── backend.tf
│   ├── staging/
│   │   ├── main.tf
│   │   ├── terraform.tfvars
│   │   └── backend.tf
│   └── prod/
│       ├── main.tf
│       ├── terraform.tfvars
│       └── backend.tf
│
├── ci-cd/                               # CI/CD pipeline definitions
│   ├── github-actions/
│   │   └── terraform.yml
│   ├── gitlab-ci/
│   │   └── .gitlab-ci.yml
│   └── jenkins/
│       └── Jenkinsfile
│
├── docs/                                # Documentation (matches sidebar)
│   ├── usage-guide.md
│   ├── troubleshooting.md
│   ├── contributing.md
│   ├── overview.md
│   ├── system-requirements.md
│   └── testing-strategy.md
│
├── scripts/                             # Helper scripts
│   ├── init-backend.sh
│   ├── import-existing.sh
│   └── rotate-api-token.sh
│
└── tests/                               # Automated tests
    ├── dns_test.go
    ├── firewall_test.go
    └── validate.sh
```

---

## Prerequisites

1. **Terraform** >= 1.6.0
2. **Cloudflare Account** with API Token
3. **Domain** added to Cloudflare (`umakant.us`)
4. **AWS S3 Bucket** (for remote state) — or use Terraform Cloud
5. **Git** & **GitHub** account

---

## Quick Start

```bash
# 1. Clone the repository
git clone https://github.com/<your-username>/cloudflare-terraform-pipeline.git
cd cloudflare-terraform-pipeline

# 2. Copy and configure variables
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your Cloudflare API token and zone ID

# 3. Initialize Terraform
terraform init

# 4. Preview changes
terraform plan

# 5. Apply configuration
terraform apply
```

For environment-specific deployment:

```bash
cd environments/dev
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

---

## Quick Links

| Document | Description |
|----------|-------------|
| [Usage Guide](docs/usage-guide.md) | How to use this pipeline day-to-day |
| [Troubleshooting](docs/troubleshooting.md) | Common issues & fixes |
| [Contributing](docs/contributing.md) | How to contribute to this repo |
| [Overview](docs/overview.md) | Architecture & design decisions |
| [System Requirements](docs/system-requirements.md) | Software & access requirements |
| [Testing Strategy](docs/testing-strategy.md) | How we test infrastructure code |

---

## License

MIT License — see [LICENSE](LICENSE) for details.

**Maintained by:** Umakant Singh (`umakants.mail@gmail.com`)

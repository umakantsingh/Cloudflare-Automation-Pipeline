# 💻 System Requirements

## Software Requirements

| Tool | Version | Required | Purpose |
|------|---------|----------|---------|
| **Terraform** | >= 1.6.0 | ✅ Yes | Infrastructure provisioning |
| **Git** | >= 2.30 | ✅ Yes | Version control |
| **AWS CLI** | >= 2.0 | ⚠️ For S3 backend | State backend management |
| **curl** | Any | ⚠️ For verification | Health check scripts |
| **jq** | >= 1.6 | ⚡ Optional | JSON parsing for scripts |
| **tflint** | Latest | ⚡ Optional | Terraform linting |
| **checkov** | Latest | ⚡ Optional | Security scanning |
| **make** | Any | ⚡ Optional | Developer shortcuts |

## Cloudflare Requirements

| Requirement | Details |
|-------------|---------|
| **Account** | Cloudflare account (free tier works for basic setup) |
| **Domain** | `umakant.us` added to Cloudflare with active nameservers |
| **API Token** | With permissions: Zone:Read, DNS:Edit, Firewall:Edit, SSL:Edit |
| **Zone ID** | Found in Cloudflare Dashboard → Overview → right sidebar |
| **Account ID** | Found in Cloudflare Dashboard → Overview → right sidebar |

### API Token Permissions (Recommended)

Create a token at: https://dash.cloudflare.com/profile/api-tokens

```
Zone Resources:
  ├── Zone → Zone → Read
  ├── Zone → Zone Settings → Edit
  ├── Zone → DNS → Edit
  ├── Zone → Firewall Services → Edit
  ├── Zone → Page Rules → Edit
  ├── Zone → SSL and Certificates → Edit
  └── Zone → Workers Routes → Edit

Account Resources:
  ├── Account → Workers Scripts → Edit
  ├── Account → Cloudflare Tunnel → Edit
  ├── Account → Access: Apps and Policies → Edit
  └── Account → Load Balancing → Edit

Zone Scope: umakant.us
```

## Cloud Requirements (for Remote State)

| Service | Purpose | Free Tier? |
|---------|---------|------------|
| **AWS S3** | Terraform state storage | Yes (5 GB) |
| **AWS DynamoDB** | State locking | Yes (25 GB) |

Alternative: **Terraform Cloud** (free for up to 5 users)

## Installation

```bash
# macOS
brew install terraform git awscli jq tflint

# Ubuntu/Debian
sudo apt-get install -y git curl jq make
# Terraform: https://developer.hashicorp.com/terraform/install

# Verify installations
terraform version
git version
aws --version
```

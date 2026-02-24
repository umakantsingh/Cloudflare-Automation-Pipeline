###############################################################################
# Provider Configuration
# Repository: cloudflare-terraform-pipeline
# Domain:     umakant.us
###############################################################################

# ─────────────────────────────────────────────────────────────────────────────
# Cloudflare Provider
# Auth: API Token (recommended) or Global API Key + Email
#
# Set via environment variables:
#   export CLOUDFLARE_API_TOKEN="your-api-token-here"
#   — OR —
#   export CLOUDFLARE_EMAIL="umakants.mail@gmail.com"
#   export CLOUDFLARE_API_KEY="your-global-api-key"
# ─────────────────────────────────────────────────────────────────────────────

provider "cloudflare" {
  # API Token is preferred over Global API Key
  # Token should have the following permissions:
  #   - Zone:Zone:Read
  #   - Zone:Zone Settings:Edit
  #   - Zone:DNS:Edit
  #   - Zone:Firewall Services:Edit
  #   - Zone:Page Rules:Edit
  #   - Zone:SSL and Certificates:Edit
  #   - Zone:Workers Routes:Edit
  #   - Account:Cloudflare Tunnel:Edit
  #   - Account:Access: Apps and Policies:Edit
  #   - Account:Workers Scripts:Edit
  #   - Account:Load Balancing:Edit
  api_token = var.cloudflare_api_token
}

# ─────────────────────────────────────────────────────────────────────────────
# AWS Provider — for S3 remote state backend only
# ─────────────────────────────────────────────────────────────────────────────

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "cloudflare-terraform-pipeline"
      ManagedBy   = "terraform"
      Environment = var.environment
      Owner       = "umakants.mail@gmail.com"
    }
  }
}

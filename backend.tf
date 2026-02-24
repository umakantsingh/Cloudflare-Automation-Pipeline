###############################################################################
# Remote State Backend Configuration
# Repository: cloudflare-terraform-pipeline
#
# IMPORTANT: Update the bucket name and region before running terraform init.
# You can create the S3 bucket using: scripts/init-backend.sh
#
# Alternative: Use Terraform Cloud by replacing the S3 backend below.
###############################################################################

terraform {
  backend "s3" {
    bucket         = "umakant-us-terraform-state"
    key            = "cloudflare/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"

    # Uncomment if using AWS SSO or named profiles
    # profile = "default"
  }

  # ─────────────────────────────────────────────────────────────────────────
  # Alternative: Terraform Cloud Backend
  # Uncomment below and comment out the S3 backend above to use TF Cloud
  # ─────────────────────────────────────────────────────────────────────────
  # cloud {
  #   organization = "umakant-org"
  #   workspaces {
  #     name = "cloudflare-pipeline"
  #   }
  # }
}

# ─────────────────────────────────────────────────────────────────────────────
# Alternative: Local Backend (for development/testing only)
# ─────────────────────────────────────────────────────────────────────────────
# terraform {
#   backend "local" {
#     path = "terraform.tfstate"
#   }
# }

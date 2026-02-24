###############################################################################
# Terraform & Provider Version Constraints
# Repository: cloudflare-terraform-pipeline
# Domain:     umakant.us
###############################################################################

terraform {
  required_version = ">= 1.6.0"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 4.48.0"
    }
    # Used for remote state encryption and secrets
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    # Used for generating random suffixes and passwords
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    # Used for local file operations (worker scripts, etc.)
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
    # Used for null provisioners and triggers
    null = {
      source  = "hashicorp/null"
      version = "~> 3.2"
    }
  }
}

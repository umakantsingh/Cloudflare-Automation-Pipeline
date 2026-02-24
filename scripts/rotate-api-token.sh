#!/bin/bash
###############################################################################
# rotate-api-token.sh — Rotate Cloudflare API token
# Reminder script to rotate tokens periodically
###############################################################################

echo "🔑 API Token Rotation Checklist for umakant.us"
echo ""
echo "1. Go to: https://dash.cloudflare.com/profile/api-tokens"
echo "2. Create a new token with the same permissions"
echo "3. Update these locations with the new token:"
echo "   - GitHub Secrets: CLOUDFLARE_API_TOKEN"
echo "   - GitLab CI Variables (if using GitLab)"
echo "   - Jenkins Credentials (if using Jenkins)"
echo "   - Local terraform.tfvars (if testing locally)"
echo "4. Verify the new token: terraform plan"
echo "5. Delete the old token from Cloudflare dashboard"
echo ""
echo "Recommended rotation: Every 90 days"

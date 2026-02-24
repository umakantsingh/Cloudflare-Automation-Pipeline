#!/bin/bash
###############################################################################
# import-existing.sh — Import existing Cloudflare resources into Terraform state
# Domain: umakant.us
#
# Usage: ./scripts/import-existing.sh
# Requires: CLOUDFLARE_API_TOKEN and CLOUDFLARE_ZONE_ID environment variables
###############################################################################

set -euo pipefail

: "${CLOUDFLARE_API_TOKEN:?Set CLOUDFLARE_API_TOKEN environment variable}"
: "${CLOUDFLARE_ZONE_ID:?Set CLOUDFLARE_ZONE_ID environment variable}"

API_BASE="https://api.cloudflare.com/client/v4"
AUTH_HEADER="Authorization: Bearer ${CLOUDFLARE_API_TOKEN}"

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Cloudflare Resource Import Tool — umakant.us            ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

# ─── List DNS Records ─────────────────────────────────────────────────────────
echo "📋 Existing DNS Records:"
echo "────────────────────────"

RECORDS=$(curl -s -X GET "${API_BASE}/zones/${CLOUDFLARE_ZONE_ID}/dns_records" \
    -H "${AUTH_HEADER}" \
    -H "Content-Type: application/json")

echo "${RECORDS}" | jq -r '.result[] | "  \(.type)\t\(.name)\t→ \(.content)\tID: \(.id)"'

echo ""
echo "📋 Import Commands (copy and run these):"
echo "─────────────────────────────────────────"

echo "${RECORDS}" | jq -r '.result[] | "terraform import '\''module.dns.cloudflare_record.records[\"\(.type)-\(.name)\"]\'\'' \(.zone_id)/\(.id)"'

echo ""
echo "────────────────────────────────────────────────────────────"
echo "Review the commands above and run them after 'terraform init'"
echo "────────────────────────────────────────────────────────────"

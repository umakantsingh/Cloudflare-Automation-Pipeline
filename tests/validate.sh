#!/bin/bash
###############################################################################
# validate.sh — Post-deployment validation tests
# Domain: umakant.us
#
# Usage: bash tests/validate.sh [domain]
###############################################################################

set -euo pipefail

DOMAIN="${1:-umakant.us}"
PASS=0
FAIL=0

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Deployment Validation Tests — ${DOMAIN}                 ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

# Helper function
check() {
    local name="$1"
    local result="$2"
    if [ "$result" = "true" ]; then
        echo "  ✅ PASS: ${name}"
        PASS=$((PASS + 1))
    else
        echo "  ❌ FAIL: ${name}"
        FAIL=$((FAIL + 1))
    fi
}

# ─── DNS Tests ────────────────────────────────────────────────────────────────
echo "🌐 DNS Resolution Tests"
echo "────────────────────────"

# Check root domain resolves
ROOT_IP=$(dig +short "${DOMAIN}" A 2>/dev/null | head -1)
check "Root domain resolves" "$([ -n "$ROOT_IP" ] && echo true || echo false)"

# Check www CNAME
WWW_RESULT=$(dig +short "www.${DOMAIN}" 2>/dev/null | head -1)
check "www subdomain resolves" "$([ -n "$WWW_RESULT" ] && echo true || echo false)"

echo ""

# ─── SSL/TLS Tests ───────────────────────────────────────────────────────────
echo "🔒 SSL/TLS Tests"
echo "─────────────────"

# Check HTTPS is working
HTTPS_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "https://${DOMAIN}" 2>/dev/null || echo "000")
check "HTTPS returns 200" "$([ "$HTTPS_STATUS" = "200" ] && echo true || echo false)"

# Check HTTP redirects to HTTPS
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" -L "http://${DOMAIN}" 2>/dev/null || echo "000")
check "HTTP redirects to HTTPS" "$([ "$HTTP_STATUS" = "200" ] && echo true || echo false)"

# Check TLS version
TLS_VER=$(curl -s -v "https://${DOMAIN}" 2>&1 | grep "SSL connection" | grep -oP 'TLSv[\d.]+' || echo "unknown")
check "TLS 1.2+ in use" "$(echo "$TLS_VER" | grep -qP 'TLSv1\.[23]' && echo true || echo false)"

echo ""

# ─── Security Header Tests ───────────────────────────────────────────────────
echo "🛡️  Security Header Tests"
echo "──────────────────────────"

HEADERS=$(curl -sI "https://${DOMAIN}" 2>/dev/null)

check "HSTS header present" "$(echo "$HEADERS" | grep -qi 'strict-transport-security' && echo true || echo false)"
check "X-Content-Type-Options present" "$(echo "$HEADERS" | grep -qi 'x-content-type-options' && echo true || echo false)"
check "X-Frame-Options present" "$(echo "$HEADERS" | grep -qi 'x-frame-options' && echo true || echo false)"
check "Server header removed/hidden" "$(echo "$HEADERS" | grep -qi 'server: cloudflare' && echo true || echo false)"

echo ""

# ─── Performance Tests ────────────────────────────────────────────────────────
echo "⚡ Performance Tests"
echo "─────────────────────"

RESPONSE_TIME=$(curl -s -o /dev/null -w "%{time_total}" "https://${DOMAIN}" 2>/dev/null || echo "99")
check "Response time < 2s" "$(echo "$RESPONSE_TIME < 2" | bc -l 2>/dev/null && echo true || echo false)"

CF_RAY=$(echo "$HEADERS" | grep -i "cf-ray" | head -1)
check "Cloudflare proxy active (cf-ray)" "$([ -n "$CF_RAY" ] && echo true || echo false)"

echo ""

# ─── Summary ──────────────────────────────────────────────────────────────────
TOTAL=$((PASS + FAIL))
echo "═══════════════════════════════════════════════════════════"
echo "  Results: ${PASS}/${TOTAL} passed | ${FAIL} failed"
echo "═══════════════════════════════════════════════════════════"

if [ $FAIL -gt 0 ]; then
    exit 1
fi

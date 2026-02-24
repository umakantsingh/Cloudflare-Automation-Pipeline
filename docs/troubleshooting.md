# 🔧 Troubleshooting

## Common Issues & Solutions

### 1. "Error: Invalid API token"

**Cause:** Cloudflare API token is missing, expired, or has insufficient permissions.

**Fix:**
```bash
# Verify your token works
curl -X GET "https://api.cloudflare.com/client/v4/user/tokens/verify" \
  -H "Authorization: Bearer YOUR_TOKEN"

# Required token permissions:
#   Zone:Zone:Read, Zone:DNS:Edit, Zone:Firewall:Edit,
#   Zone:SSL:Edit, Zone:Page Rules:Edit, Account:Workers:Edit
```

### 2. "Error: Resource already exists"

**Cause:** Trying to create a resource that already exists in Cloudflare.

**Fix:** Import the existing resource:
```bash
terraform import 'module.dns.cloudflare_record.records["CNAME-www"]' \
  ZONE_ID/RECORD_ID
```

### 3. "Error acquiring state lock"

**Cause:** Previous Terraform run crashed or another user is running simultaneously.

**Fix:**
```bash
# Force unlock (use with caution)
terraform force-unlock LOCK_ID

# Check DynamoDB for stale locks
aws dynamodb scan --table-name terraform-state-lock
```

### 4. "Error: Provider version constraint"

**Cause:** Provider version mismatch.

**Fix:**
```bash
# Update lock file
terraform init -upgrade

# Pin specific version in versions.tf if needed
```

### 5. "Error: zone_id is required"

**Cause:** Missing variable values.

**Fix:**
```bash
# Ensure terraform.tfvars exists and has all required values
cp terraform.tfvars.example terraform.tfvars
# Edit and fill in: cloudflare_api_token, cloudflare_zone_id, etc.
```

### 6. SSL Certificate Issues

**Symptom:** "ERR_SSL_VERSION_OR_CIPHER_MISMATCH" on your domain.

**Fix:**
- Ensure SSL mode matches your origin server setup
- `flexible` → origin has NO SSL certificate
- `full` → origin has self-signed or any SSL cert
- `strict` → origin has valid CA-signed certificate

### 7. Page Rules Not Working

**Cause:** Page rules are processed in priority order; a higher-priority rule may override yours.

**Fix:**
- Check rule priorities in `modules/page-rules/main.tf`
- Lower priority number = higher priority
- Maximum 3 free page rules (upgrade for more)

### 8. Workers Not Deploying

**Cause:** Worker script syntax error or route conflict.

**Fix:**
```bash
# Test worker locally with wrangler
npx wrangler dev modules/workers/scripts/security-headers.js

# Check for route conflicts
curl -X GET "https://api.cloudflare.com/client/v4/zones/ZONE_ID/workers/routes" \
  -H "Authorization: Bearer TOKEN"
```

## Getting Help

- Cloudflare API Docs: https://developers.cloudflare.com/api
- Terraform Cloudflare Provider: https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs
- Open an issue: https://github.com/YOUR_USERNAME/cloudflare-terraform-pipeline/issues

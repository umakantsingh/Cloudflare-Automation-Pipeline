# 📖 Usage Guide

## Day-to-Day Operations

### Adding a DNS Record

1. Open `terraform.tfvars` (or environment-specific tfvars)
2. Add your record to the `dns_records` list:

```hcl
dns_records = [
  # ... existing records ...
  {
    name    = "new-subdomain"
    type    = "CNAME"
    value   = "umakant.us"
    proxied = true
  }
]
```

3. Run `make plan` to preview → `make apply` to deploy

### Enabling a New Module

Toggle modules in `terraform.tfvars`:

```hcl
enable_workers    = true   # Enable Cloudflare Workers
enable_zero_trust = true   # Enable tunnels & gateway
```

### Environment Deployment

```bash
# Deploy to dev
make dev

# Deploy to staging (review first)
make staging

# Deploy to production (requires confirmation)
make prod
```

### Importing Existing Resources

If you have existing Cloudflare resources, import them:

```bash
# Import a DNS record
terraform import 'module.dns.cloudflare_record.records["A-umakant.us"]' \
  <zone_id>/<record_id>

# Import zone settings
terraform import module.dns.cloudflare_zone_settings_override.settings <zone_id>

# Find record IDs via Cloudflare API:
curl -X GET "https://api.cloudflare.com/client/v4/zones/<zone_id>/dns_records" \
  -H "Authorization: Bearer <api_token>" | jq '.result[] | {id, name, type}'
```

### Checking Drift

```bash
# Manual drift check
cd environments/prod
terraform plan -var-file=terraform.tfvars

# Automated drift detection runs daily via GitHub Actions
```

### Rolling Back

```bash
# View state history (if using S3 with versioning)
aws s3api list-object-versions \
  --bucket umakant-us-terraform-state \
  --prefix cloudflare/prod/terraform.tfstate

# Restore a previous state version
aws s3api get-object \
  --bucket umakant-us-terraform-state \
  --key cloudflare/prod/terraform.tfstate \
  --version-id <version_id> \
  terraform.tfstate.backup
```

## Common Tasks

| Task | Command |
|------|---------|
| Format code | `make fmt` |
| Validate config | `make validate` |
| Preview changes | `make plan` |
| Apply changes | `make apply` |
| List all resources | `make state-list` |
| Show outputs | `make output` |
| Generate docs | `make docs-gen` |

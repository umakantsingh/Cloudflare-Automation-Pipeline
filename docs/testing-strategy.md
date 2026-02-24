# 🧪 Testing Strategy

## Test Pyramid for Infrastructure Code

```
          ┌──────────────┐
          │  Integration │  ← Verify deployed resources via API
          │    Tests     │
          ├──────────────┤
          │  Plan-based  │  ← Validate Terraform plan output
          │    Tests     │
          ├──────────────┤
          │    Static    │  ← Format, validate, lint, security scan
          │   Analysis   │
          └──────────────┘
```

## Layer 1: Static Analysis (Every PR)

| Tool | What it Checks | Command |
|------|---------------|---------|
| `terraform fmt` | Code formatting | `make fmt-check` |
| `terraform validate` | Syntax & config validity | `make validate` |
| `tflint` | Best practices & deprecated syntax | `make lint` |
| `checkov` | Security misconfigurations | CI pipeline |
| `tfsec` | Security vulnerabilities | CI pipeline |

## Layer 2: Plan Validation (Every PR)

- `terraform plan` runs in CI for every pull request
- Plan output is posted as a PR comment for review
- No resources are modified — safe to run on every commit
- Reviewers verify: no unexpected destroys, correct resource counts

## Layer 3: Integration Tests (Post-Apply)

### Smoke Tests (Automated)

```bash
# tests/validate.sh runs after every apply:
# 1. DNS resolution check
# 2. SSL certificate validation
# 3. Security headers verification
# 4. HTTP status code check
```

### Terratest (Go-based)

For comprehensive testing, Terratest can validate actual infrastructure:

```go
// tests/dns_test.go
func TestDNSRecords(t *testing.T) {
    // Verify DNS records resolve correctly
    // Verify SSL mode is strict
    // Verify firewall rules are active
}
```

## Layer 4: Drift Detection (Scheduled)

- GitHub Actions cron job runs daily at 6 AM UTC
- Compares actual Cloudflare state against Terraform state
- Creates GitHub Issue if drift is detected
- Prevents configuration drift from manual dashboard changes

## Running Tests Locally

```bash
# Run all static checks
make fmt-check
make validate
make lint

# Run smoke tests
bash tests/validate.sh

# Run full plan
make plan
```

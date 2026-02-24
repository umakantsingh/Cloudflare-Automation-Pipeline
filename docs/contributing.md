# 🤝 Contributing

## How to Contribute

### Branch Strategy

```
main          ← production deployments (protected)
├── develop   ← integration branch
│   ├── feature/add-worker-script
│   ├── feature/update-waf-rules
│   └── fix/dns-record-typo
```

### Workflow

1. **Fork** the repository
2. **Create** a feature branch: `git checkout -b feature/my-change`
3. **Make** your changes
4. **Format**: `make fmt`
5. **Validate**: `make validate`
6. **Commit**: Use conventional commits (`feat:`, `fix:`, `docs:`, `chore:`)
7. **Push** and open a **Pull Request**
8. **Review** the Terraform plan output posted by CI
9. **Merge** after approval

### Commit Convention

```
feat: add new DNS record for blog subdomain
fix: correct SSL mode from full to strict
docs: update troubleshooting guide
chore: upgrade Cloudflare provider to v4.48
refactor: extract firewall rules into separate module
```

### Code Standards

- Run `terraform fmt -recursive` before committing
- All modules must have `variables.tf` and `outputs.tf`
- Add descriptions to all variables and outputs
- Use `lifecycle` blocks for critical resources
- Never hardcode secrets — use variables with `sensitive = true`

### Adding a New Module

1. Create directory under `modules/your-module/`
2. Add `main.tf`, `variables.tf`, `outputs.tf`
3. Wire it into root `main.tf` with a toggle variable
4. Add documentation to `docs/`
5. Add tests to `tests/`

### PR Checklist

- [ ] `terraform fmt` passes
- [ ] `terraform validate` passes
- [ ] Plan output reviewed
- [ ] Documentation updated
- [ ] No secrets in code

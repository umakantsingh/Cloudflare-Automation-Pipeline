###############################################################################
# Makefile — Developer Shortcuts for Cloudflare Terraform Pipeline
# Domain: umakant.us
#
# Usage:
#   make init          — Initialize Terraform
#   make plan          — Preview changes
#   make apply         — Apply changes
#   make destroy       — Tear down infrastructure
#   make fmt           — Format all .tf files
#   make validate      — Validate configuration
#   make lint          — Run tflint
#   make test          — Run all tests
#   make dev           — Deploy to dev environment
#   make staging       — Deploy to staging environment
#   make prod          — Deploy to prod environment (with confirmation)
###############################################################################

.PHONY: help init plan apply destroy fmt validate lint test clean dev staging prod

# Default target
help: ## Show this help message
	@echo "╔═══════════════════════════════════════════════════════════╗"
	@echo "║   Cloudflare Terraform Pipeline — umakant.us             ║"
	@echo "╠═══════════════════════════════════════════════════════════╣"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "║  \033[36m%-15s\033[0m %s\n", $$1, $$2}'
	@echo "╚═══════════════════════════════════════════════════════════╝"

# ─── Core Commands ────────────────────────────────────────────────────────────

init: ## Initialize Terraform (download providers, setup backend)
	terraform init -upgrade

plan: ## Preview infrastructure changes
	terraform plan -out=plan.tfplan

apply: ## Apply infrastructure changes
	terraform apply plan.tfplan

apply-auto: ## Apply without manual confirmation (CI/CD use)
	terraform apply -auto-approve

destroy: ## Destroy all managed infrastructure (DANGEROUS)
	@echo "⚠️  WARNING: This will destroy ALL infrastructure for umakant.us"
	@echo "Press Ctrl+C to cancel, or wait 10 seconds to continue..."
	@sleep 10
	terraform destroy

# ─── Code Quality ─────────────────────────────────────────────────────────────

fmt: ## Format all Terraform files
	terraform fmt -recursive

fmt-check: ## Check formatting without making changes
	terraform fmt -recursive -check

validate: ## Validate Terraform configuration
	terraform validate

lint: ## Run tflint on all modules
	@echo "Running tflint..."
	@tflint --recursive || echo "Install tflint: brew install tflint"

# ─── Environment Deployments ──────────────────────────────────────────────────

dev: ## Deploy to DEV environment
	cd environments/dev && \
	terraform init -upgrade && \
	terraform plan -var-file=terraform.tfvars -out=plan.tfplan && \
	terraform apply plan.tfplan

staging: ## Deploy to STAGING environment
	cd environments/staging && \
	terraform init -upgrade && \
	terraform plan -var-file=terraform.tfvars -out=plan.tfplan && \
	terraform apply plan.tfplan

prod: ## Deploy to PROD environment (requires manual approval)
	@echo "🚨 PRODUCTION DEPLOYMENT — umakant.us"
	@echo "This will modify production Cloudflare settings."
	@read -p "Type 'yes-deploy-prod' to continue: " confirm && \
	[ "$$confirm" = "yes-deploy-prod" ] || (echo "Aborted." && exit 1)
	cd environments/prod && \
	terraform init -upgrade && \
	terraform plan -var-file=terraform.tfvars -out=plan.tfplan && \
	terraform apply plan.tfplan

# ─── Testing ──────────────────────────────────────────────────────────────────

test: ## Run all tests
	@echo "Running validation tests..."
	@bash tests/validate.sh
	@echo "✅ All tests passed"

# ─── Utilities ────────────────────────────────────────────────────────────────

clean: ## Remove local state files and plan outputs
	rm -f *.tfplan plan.out plan.json
	rm -f environments/*/plan.tfplan
	rm -rf .terraform/

state-list: ## List all resources in Terraform state
	terraform state list

state-show: ## Show state for a specific resource (usage: make state-show RESOURCE=cloudflare_record.example)
	terraform state show $(RESOURCE)

output: ## Show all Terraform outputs
	terraform output

graph: ## Generate dependency graph (requires graphviz)
	terraform graph | dot -Tpng > docs/dependency-graph.png
	@echo "Graph saved to docs/dependency-graph.png"

docs-gen: ## Generate terraform-docs for all modules
	@for dir in modules/*/; do \
		echo "Generating docs for $$dir..."; \
		terraform-docs markdown table $$dir > $$dir/README.md 2>/dev/null || true; \
	done
	@echo "✅ Module docs generated"

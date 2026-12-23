SHELL := /bin/bash
.DEFAULT_GOAL := help

MODULES := \
	terraform-aws-bootstrap-state \
	terraform-aws-iam-oidc-baseline \
	terraform-aws-vpc-baseline \
	terraform-aws-data-layer \
	terraform-aws-eks-platform \
	terraform-aws-edge-and-serverless

TF_IN_AUTOMATION := true
TF_INPUT := false
TRIVY_SEVERITY := HIGH,CRITICAL
CHECKOV_SKIP := CKV_AWS_18,CKV_AWS_23,CKV_AWS_25

export TF_IN_AUTOMATION TF_INPUT

.PHONY: help fmt fmt-check tflint validate checkov trivy check clean

help: ## Show available targets
	@grep -E '^[a-zA-Z0-9_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-14s %s\n", $$1, $$2}'

fmt: ## Format all modules and examples in place
	@set -euo pipefail; \
	for mod in $(MODULES); do \
		echo "==> terraform fmt $$mod"; \
		terraform fmt -recursive "$$mod"; \
	done

fmt-check: ## Verify formatting across all modules and examples
	@set -euo pipefail; \
	for mod in $(MODULES); do \
		echo "==> terraform fmt -check $$mod"; \
		terraform fmt -check -recursive "$$mod"; \
	done

tflint: ## Run tflint across all modules
	@set -euo pipefail; \
	for mod in $(MODULES); do \
		echo "==> tflint $$mod"; \
		tflint --init --config "$(CURDIR)/.tflint.hcl" --chdir "$$mod" >/dev/null; \
		tflint --config "$(CURDIR)/.tflint.hcl" --chdir "$$mod" --recursive --format compact; \
	done

validate: ## Run terraform init -backend=false and validate on modules + examples/complete
	@set -euo pipefail; \
	for mod in $(MODULES); do \
		echo "==> validate $$mod"; \
		terraform -chdir="$$mod" init -backend=false -input=false >/dev/null; \
		terraform -chdir="$$mod" validate; \
		if [ -d "$$mod/examples/complete" ]; then \
			echo "==> validate $$mod/examples/complete"; \
			terraform -chdir="$$mod/examples/complete" init -backend=false -input=false >/dev/null; \
			terraform -chdir="$$mod/examples/complete" validate; \
		fi; \
	done

checkov: ## Run Checkov IaC scan across all modules
	@set -euo pipefail; \
	for mod in $(MODULES); do \
		echo "==> checkov $$mod"; \
		checkov \
			--directory "$$mod" \
			--framework terraform \
			--compact \
			--skip-check "$(CHECKOV_SKIP)"; \
	done

trivy: ## Run Trivy config scan across all modules
	@set -euo pipefail; \
	for mod in $(MODULES); do \
		echo "==> trivy config $$mod"; \
		trivy config \
			--severity "$(TRIVY_SEVERITY)" \
			--exit-code 1 \
			--format table \
			"$$mod"; \
	done

check: fmt-check tflint validate checkov trivy ## Run full local CI parity suite

clean: ## Remove local .terraform caches and packaged Lambda zips
	@set -euo pipefail; \
	for mod in $(MODULES); do \
		rm -rf "$$mod/.terraform" "$$mod/.build" "$$mod/examples/complete/.terraform"; \
	done
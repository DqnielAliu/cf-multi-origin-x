# Makefile for Terraform Project

# Project Configuration
TF_PLAN := terraform.plan

# Terraform Executable
TF := terraform

# Colors for output
RED := $(shell tput setaf 1)
GREEN := $(shell tput setaf 2)
YELLOW := $(shell tput setaf 3)
BLUE := $(shell tput setaf 4)
RESET := $(shell tput sgr0)

.PHONY: help init plan apply destroy fmt validate clean

help:
	@printf "$(BLUE)Usage: make <target> $(RESET)\n\n"
	@printf "$(GREEN)Available targets:$(RESET)\n"
	@sed -n -e 's/^\([^:@]*\):.*#: \(.*\)/ \t \1  |\2/p' makefile | column -t -s '|'

init: #: Initialize Terraform
	@echo "$(GREEN)Initializing Terraform...$(RESET)"
	$(TF) init -upgrade

fmt: #: Format Terraform configuration
	@echo "$(GREEN)Formatting Terraform configuration...$(RESET)"
	$(TF) fmt --recursive

validate: fmt#: Validate Terraform configuration
	@echo "$(GREEN)Validating Terraform configuration...$(RESET)"
	$(TF) validate

plan: validate #: Generate Terraform execution plan
	@echo "$(GREEN)Generating Terraform plan...$(RESET)"
	$(TF) plan -out=$(TF_PLAN)

apply: validate #: Apply Terraform configuration
	@echo "$(BLUE)Generating Terraform plan...$(RESET)"
	$(TF) plan -out=$(TF_PLAN) > /dev/null 2>&1
	@echo "$(GREEN)Applying Terraform configuration...$(RESET)"
	$(TF) apply -auto-approve $(TF_PLAN) 

destroy: #: Destroy Terraform resources
	@echo "$(RED)Destroying Terraform resources...$(RESET)"
	$(TF) destroy -auto-approve

# clean: #: Clean up Terraform files
# 	@echo "$(RED)Cleaning up Terraform files...$(RESET)"
# 	rm -f $(TF_PLAN)
# 	rm -rf .terraform
# 	rm -rf terraform.tfstate
# 	rm -rf .terraform.lock.hcl

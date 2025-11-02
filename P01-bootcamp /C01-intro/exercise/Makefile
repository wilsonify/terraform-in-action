# Makefile for LocalStack and OPA testing with web_app module

.PHONY: help setup start stop test-opa test-localstack plan apply destroy clean logs

# Default target
help:
	@echo "Available commands:"
	@echo "  setup         - Install prerequisites"
	@echo "  start         - Start LocalStack and OPA services"
	@echo "  stop          - Stop LocalStack and OPA services"
	@echo "  test-opa      - Run OPA policy validation tests"
	@echo "  test-localstack - Run full LocalStack integration tests"
	@echo "  plan          - Plan Terraform deployment"
	@echo "  apply         - Apply Terraform configuration"
	@echo "  destroy       - Destroy Terraform resources"
	@echo "  clean         - Clean up all resources and containers"
	@echo "  logs          - Show service logs"

# Install prerequisites
setup:
	@echo "📦 Installing prerequisites..."
	@echo "Note: This script assumes you have Docker installed"
	@if ! command -v terraform &> /dev/null; then \
		echo "Installing Terraform..."; \
		curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo apt-key add -; \
		sudo apt-add-repository "deb [arch=amd64] https://apt.releases.hashicorp.com $$(lsb_release -cs) main"; \
		sudo apt-get update && sudo apt-get install -y terraform; \
	fi
	@if ! command -v opa &> /dev/null; then \
		echo "Installing OPA..."; \
		curl -L -o opa https://openpolicyagent.org/downloads/latest/opa_linux_amd64; \
		chmod +x opa; \
		sudo mv opa /usr/local/bin/; \
	fi
	@if ! command -v hcl2json &> /dev/null; then \
		echo "Installing hcl2json..."; \
		go install github.com/tmccombs/hcl2json@latest; \
	fi
	@echo "✅ Prerequisites installed"

# Start services
start:
	@echo "🚀 Starting LocalStack and OPA services..."
	docker-compose up -d
	@echo "⏳ Waiting for services to be ready..."
	@sleep 10
	@echo "✅ Services started"

# Stop services
stop:
	@echo "🛑 Stopping services..."
	docker-compose down
	@echo "✅ Services stopped"

# Test OPA policies
test-opa:
	@echo "🧪 Running OPA policy validation tests..."
	./test-opa.sh

# Test LocalStack integration
test-localstack:
	@echo "🧪 Running LocalStack integration tests..."
	./test-localstack.sh

# Terraform plan
plan:
	@echo "📋 Planning Terraform deployment..."
	export AWS_ACCESS_KEY_ID=test && \
	export AWS_SECRET_ACCESS_KEY=test && \
	export AWS_DEFAULT_REGION=us-west-2 && \
	export AWS_ENDPOINT_URL=http://localhost:4566 && \
	terraform plan

# Terraform apply
apply:
	@echo "🚀 Applying Terraform configuration..."
	export AWS_ACCESS_KEY_ID=test && \
	export AWS_SECRET_ACCESS_KEY=test && \
	export AWS_DEFAULT_REGION=us-west-2 && \
	export AWS_ENDPOINT_URL=http://localhost:4566 && \
	terraform apply -auto-approve

# Terraform destroy
destroy:
	@echo "💥 Destroying Terraform resources..."
	export AWS_ACCESS_KEY_ID=test && \
	export AWS_SECRET_ACCESS_KEY=test && \
	export AWS_DEFAULT_REGION=us-west-2 && \
	export AWS_ENDPOINT_URL=http://localhost:4566 && \
	terraform destroy -auto-approve

# Clean up everything
clean: destroy
	@echo "🧹 Cleaning up all resources..."
	docker-compose down -v
	docker system prune -f
	rm -f *.json tfplan
	@echo "✅ Cleanup completed"

# Show logs
logs:
	docker-compose logs -f

# Initialize Terraform
init:
	@echo "🔧 Initializing Terraform..."
	terraform init -upgrade

# Quick development workflow
dev: init start test-opa apply
	@echo "🎉 Development environment ready!"

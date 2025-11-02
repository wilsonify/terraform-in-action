#!/bin/bash

# Test script for OPA policy validation
# This script converts Terraform HCL to JSON and validates against OPA policies

set -e

echo "🔍 Testing OPA Policy Validation for Web App Module"
echo "=================================================="

# Check if required tools are installed
check_tool() {
    if ! command -v $1 &> /dev/null; then
        echo "❌ $1 is not installed. Please install $1 and try again."
        exit 1
    fi
}

echo "📋 Checking required tools..."
check_tool "opa"
check_tool "hcl2json"
check_tool "jq"
echo "✅ All required tools are installed"

# Convert Terraform files to JSON
echo "🔄 Converting Terraform HCL to JSON..."
hcl2json localstack.tf > localstack.json
hcl2json providers-localstack.tf > providers-localstack.json
echo "✅ Terraform files converted to JSON"

# Test OPA policy against valid configuration
echo "🧪 Testing OPA policy against valid configuration..."
opa eval --fail \
  -i localstack.json \
  -i providers-localstack.json \
  -d policy/web_app_validation.rego \
  'data.web_app_validation.allow'

if [ $? -eq 0 ]; then
    echo "✅ Valid configuration passed OPA policy checks"
else
    echo "❌ Valid configuration failed OPA policy checks"
    exit 1
fi

# Create a test configuration that should fail
echo "🧪 Testing OPA policy against invalid configuration..."
cat > test-invalid.tf << 'EOF'
variable "whitelist_localstack" {
  type    = list(string)
  default = ["0.0.0.0/0"]  # Invalid: unrestricted access
}

variable "web_image_id_localstack" {
  type        = string
  default     = "ami-12345678"  # Invalid: not Ubuntu
}

variable "web_instance_type_localstack" {
  type        = string
  default     = "m5.large"  # Invalid: not in approved list
}

variable "web_desired_capacity_localstack" {
  type        = number
  default     = 15  # Invalid: exceeds max desired capacity
}

variable "web_max_size_localstack" {
  type        = number
  default     = 25  # Invalid: exceeds max size
}

variable "web_min_size_localstack" {
  type        = number
  default     = 1
}

module "web_app_localstack" {
  source = "./modules/web_app"

  web_image_id         = "ami-12345678"  # Invalid: not Ubuntu
  web_instance_type    = "m5.large"      # Invalid: not approved
  web_desired_capacity = 15              # Invalid: exceeds limit
  web_max_size         = 25              # Invalid: exceeds limit
  web_min_size         = 1
  subnets              = ["subnet-12345"]
  security_groups      = ["sg-12345"]
  web_app              = "test-invalid"
}
EOF

# Convert invalid config to JSON and test
hcl2json test-invalid.tf > test-invalid.json

# Test that invalid configuration fails (this should show violations)
echo "🔍 Checking for policy violations in invalid configuration..."
opa eval \
  -i test-invalid.json \
  -d policy/web_app_validation.rego \
  'data.web_app_validation.violation' | jq .

# Cleanup
echo "🧹 Cleaning up test files..."
rm -f localstack.json providers-localstack.json test-invalid.tf test-invalid.json

echo "✅ OPA policy validation tests completed successfully!"

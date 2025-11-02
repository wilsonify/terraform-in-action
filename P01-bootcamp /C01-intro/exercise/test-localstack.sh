#!/bin/bash

# Test script for LocalStack integration with web_app module
# This script deploys the infrastructure to LocalStack and validates it

set -e

echo "🚀 Testing LocalStack Integration for Web App Module"
echo "==================================================="

# Check if required tools are installed
check_tool() {
    if ! command -v $1 &> /dev/null; then
        echo "❌ $1 is not installed. Please install $1 and try again."
        exit 1
    fi
}

echo "📋 Checking required tools..."
check_tool "terraform"
check_tool "docker"
check_tool "docker-compose"
check_tool "aws"
echo "✅ All required tools are installed"

# Check if Docker is running
if ! docker info &> /dev/null; then
    echo "❌ Docker is not running. Please start Docker and try again."
    exit 1
fi
echo "✅ Docker is running"

# Start LocalStack and OPA services
echo "🐳 Starting LocalStack and OPA services..."
docker-compose up -d

# Wait for services to be ready
echo "⏳ Waiting for services to be ready..."
sleep 10

# Check if LocalStack is ready
echo "🔍 Checking LocalStack health..."
for i in {1..30}; do
    if curl -s http://localhost:4566/health > /dev/null; then
        echo "✅ LocalStack is ready"
        break
    fi
    if [ $i -eq 30 ]; then
        echo "❌ LocalStack failed to start within 30 seconds"
        docker-compose logs localstack
        exit 1
    fi
    sleep 1
done

# Check if OPA is ready
echo "🔍 Checking OPA health..."
for i in {1..30}; do
    if curl -s http://localhost:8181/ > /dev/null 2>&1; then
        echo "✅ OPA is ready"
        break
    fi
    if [ $i -eq 30 ]; then
        echo "❌ OPA failed to start within 30 seconds"
        docker-compose logs opa
        exit 1
    fi
    sleep 1
done

# Configure AWS CLI for LocalStack
echo "⚙️ Configuring AWS CLI for LocalStack..."
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-west-2
export AWS_ENDPOINT_URL=http://localhost:4566

# Initialize Terraform
echo "🔧 Initializing Terraform..."
terraform init -upgrade

# Plan Terraform deployment
echo "📋 Planning Terraform deployment..."
terraform plan -out=tfplan

# Apply Terraform configuration
echo "🚀 Applying Terraform configuration..."
terraform apply -auto-approve tfplan

# Validate deployed resources
echo "🔍 Validating deployed resources..."

# Check S3 bucket
echo "📦 Checking S3 bucket..."
BUCKET_NAME=$(terraform output -raw s3_bucket_name_localstack 2>/dev/null || echo "")
if [ -n "$BUCKET_NAME" ]; then
    aws s3 ls --endpoint-url=http://localhost:4566 "$BUCKET_NAME"
    echo "✅ S3 bucket created successfully"
else
    echo "⚠️ Could not retrieve S3 bucket name"
fi

# Check ELB
echo "⚖️ Checking ELB..."
ELB_DNS=$(terraform output -raw dns_name_localstack 2>/dev/null || echo "")
if [ -n "$ELB_DNS" ]; then
    echo "✅ ELB created with DNS: $ELB_DNS"
else
    echo "⚠️ Could not retrieve ELB DNS name"
fi

# Check Auto Scaling Group
echo "📈 Checking Auto Scaling Group..."
ASG_NAME=$(terraform output -raw autoscaling_group_name_localstack 2>/dev/null || echo "")
if [ -n "$ASG_NAME" ]; then
    echo "✅ Auto Scaling Group created: $ASG_NAME"
else
    echo "⚠️ Could not retrieve Auto Scaling Group name"
fi

# Test OPA policy against deployed configuration
echo "🧪 Testing OPA policy against deployed configuration..."
./test-opa.sh

# Cleanup
echo "🧹 Cleaning up Terraform deployment..."
terraform destroy -auto-approve

echo "✅ LocalStack integration tests completed successfully!"

# Optional: Stop services
read -p "Do you want to stop LocalStack and OPA services? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🛑 Stopping services..."
    docker-compose down
    echo "✅ Services stopped"
fi

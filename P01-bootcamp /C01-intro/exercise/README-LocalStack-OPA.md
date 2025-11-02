# Web App Module with LocalStack and Open Policy Agent

This directory contains a complete setup for running the web_app module locally using LocalStack and Open Policy Agent (OPA) for policy validation.

## Overview

The setup provides:
- **LocalStack**: Local AWS cloud environment for testing
- **OPA**: Policy as Code validation for Terraform configurations
- **Automated Testing**: Scripts to validate both infrastructure and policies
- **Docker Compose**: Easy service orchestration

## Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Terraform     │    │   LocalStack    │    │      OPA        │
│                 │────│   (localhost)   │────│   (localhost)   │
│  web_app module │    │   AWS Services  │    │  Policy Engine  │
│                 │    │                 │    │                 │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## Prerequisites

Install the following tools:

```bash
# Docker and Docker Compose
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh

# Terraform
wget https://releases.hashicorp.com/terraform/1.6.0/terraform_1.6.0_linux_amd64.zip
unzip terraform_1.6.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/

# OPA
curl -L -o opa https://openpolicyagent.org/downloads/latest/opa_linux_amd64
chmod +x opa
sudo mv opa /usr/local/bin/

# hcl2json (for OPA testing)
go install github.com/tmccombs/hcl2json@latest

# AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
```

## Quick Start

### 1. Start Services

```bash
# Start LocalStack and OPA
docker-compose up -d

# Verify services are running
docker-compose ps
```

### 2. Test OPA Policies

```bash
# Run OPA policy validation tests
./test-opa.sh
```

### 3. Deploy to LocalStack

```bash
# Configure AWS CLI for LocalStack
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-west-2
export AWS_ENDPOINT_URL=http://localhost:4566

# Initialize and apply Terraform
terraform init
terraform plan
terraform apply
```

### 4. Run Full Integration Tests

```bash
# Run complete test suite
./test-localstack.sh
```

## Configuration Files

### Terraform Files

- **`localstack.tf`**: LocalStack-compatible infrastructure configuration
- **`providers-localstack.tf`**: AWS provider configured for LocalStack endpoints
- **`versions.tf`**: Terraform version and provider requirements

### OPA Policy

- **`policy/web_app_validation.rego`**: Validation rules for web_app module

The policy enforces:
- ✅ Required variables are defined
- ✅ Instance types are from approved list (`t2.micro`, `t2.small`, `t3.micro`, `t3.small`)
- ✅ Auto-scaling capacity limits (max desired: 10, max size: 20)
- ✅ Security groups don't allow unrestricted access

### Docker Configuration

- **`docker-compose.yml`**: LocalStack and OPA service definitions

## Policy Validation Rules

### Instance Type Validation
Only allows cost-optimized instance types:
```rego
approved_instance_types = ["t2.micro", "t2.small", "t3.micro", "t3.small"]
```

### Auto-scaling Limits
Prevents excessive resource allocation:
```rego
max_desired_capacity = 10
max_size = 20
```

### Security Group Rules
Blocks unrestricted access:
```rego
# Prevents 0.0.0.0/0 in ingress rules
```

## Testing

### OPA Policy Testing

```bash
# Test valid configuration
opa eval --fail -i localstack.json -d policy/web_app_validation.rego 'data.web_app_validation.allow'

# View violations for invalid config
opa eval -i invalid.json -d policy/web_app_validation.rego 'data.web_app_validation.violation'
```

### LocalStack Testing

```bash
# Test AWS services locally
aws s3 ls --endpoint-url=http://localhost:4566
aws elb describe-load-balancers --endpoint-url=http://localhost:4566
```

## Development Workflow

### 1. Make Changes
Edit Terraform files or OPA policies as needed.

### 2. Validate Policies
```bash
./test-opa.sh
```

### 3. Test Infrastructure
```bash
./test-localstack.sh
```

### 4. Cleanup
```bash
terraform destroy
docker-compose down
```

## Troubleshooting

### Common Issues

**LocalStack fails to start:**
```bash
# Check logs
docker-compose logs localstack

# Ensure ports are available
netstat -tulpn | grep 4566
```

**OPA policy errors:**
```bash
# Validate policy syntax
opa fmt policy/web_app_validation.rego
opa parse policy/web_app_validation.rego
```

**Terraform provider errors:**
```bash
# Re-initialize providers
terraform init -upgrade

# Check provider configuration
terraform providers
```

### Debug Mode

Enable debug logging:
```bash
# LocalStack debug
DEBUG=1 docker-compose up

# OPA debug
docker-compose exec opa opa eval --log-level debug ...
```

## Customization

### Adding New Policies

1. Create new `.rego` file in `policy/` directory
2. Update `test-opa.sh` to include new policy
3. Add validation rules as needed

### Extending LocalStack Services

Add services to `docker-compose.yml`:
```yaml
environment:
  - SERVICES=elb,ec2,autoscaling,s3,lambda,dynamodb
```

### Custom Provider Configuration

Modify `providers-localstack.tf` for different endpoints or authentication.

## Production Considerations

This setup is designed for local development and testing. For production:

1. **Security**: Use real AWS credentials and VPC configurations
2. **Scaling**: Adjust auto-scaling limits based on workload
3. **Monitoring**: Add CloudWatch metrics and alarms
4. **Cost**: Implement cost optimization and tagging strategies

## Additional Resources

- [LocalStack Documentation](https://docs.localstack.cloud/)
- [Open Policy Agent Documentation](https://www.openpolicyagent.org/docs/latest/)
- [Terraform Provider Configuration](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [OPA for Terraform](https://www.openpolicyagent.org/docs/latest/integration.html#terraform)

## Support

For issues with:
- **LocalStack**: Check [LocalStack GitHub](https://github.com/localstack/localstack)
- **OPA**: Check [OPA GitHub](https://github.com/open-policy-agent/opa)
- **Terraform**: Check [Terraform GitHub](https://github.com/hashicorp/terraform)

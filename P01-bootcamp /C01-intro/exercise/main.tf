# LocalStack-compatible configuration for web_app module
# This configuration is optimized for local development and testing

variable "whitelist_localstack" {
  type    = list(string)
  default = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]
}

variable "web_image_id_localstack" {
  type        = string
  default     = "ami-0c02fb55956c7d316"  # Latest Ubuntu 24.04 LTS
  description = "Latest Ubuntu 24.04 LTS AMI ID for web instances"
}

variable "web_instance_type_localstack" {
  type        = string
  default     = "t2.micro"
  description = "Instance type for web servers"
}

variable "web_desired_capacity_localstack" {
  type        = number
  default     = 2
  description = "Desired capacity for auto scaling group"
}

variable "web_max_size_localstack" {
  type        = number
  default     = 4
  description = "Maximum size for auto scaling group"
}

variable "web_min_size_localstack" {
  type        = number
  default     = 1
  description = "Minimum size for auto scaling group"
}

# S3 bucket for LocalStack (simplified configuration)
resource "aws_s3_bucket" "prod_tf_course_localstack" {
  bucket = "localstack-tf-course-test"
  provider = aws.localstack
  
  tags = {
    Terraform   = "true"
    Environment = "localstack"
  }
}

# Default VPC for LocalStack
resource "aws_default_vpc" "default_localstack" {
  provider = aws.localstack
  tags = {
    Terraform   = "true"
    Environment = "localstack"
  }
}

# Default subnets for LocalStack
resource "aws_default_subnet" "default_az1_localstack" {
  provider = aws.localstack
  availability_zone = "us-west-2a"
  
  tags = {
    Terraform   = "true"
    Environment = "localstack"
  }
}

resource "aws_default_subnet" "default_az2_localstack" {
  provider = aws.localstack
  availability_zone = "us-west-2b"
  
  tags = {
    Terraform   = "true"
    Environment = "localstack"
  }
}

# Security group with more restrictive defaults for local development
resource "aws_security_group" "prod_web_localstack" {
  provider = aws.localstack
  name        = "prod_web_localstack"
  description = "Allow HTTP/HTTPS from private networks only"

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = var.whitelist_localstack
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = var.whitelist_localstack
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Terraform   = "true"
    Environment = "localstack"
  }
}

# Web app module using LocalStack endpoints
module "web_app_localstack" {
  source = "./modules/web_app"
  providers = {
    aws = aws.localstack
  }

  web_image_id         = var.web_image_id_localstack
  web_instance_type    = var.web_instance_type_localstack
  web_desired_capacity = var.web_desired_capacity_localstack
  web_max_size         = var.web_max_size_localstack
  web_min_size         = var.web_min_size_localstack
  subnets              = [aws_default_subnet.default_az1_localstack.id, aws_default_subnet.default_az2_localstack.id]
  security_groups      = [aws_security_group.prod_web_localstack.id]
  web_app              = "localstack-prod"
}

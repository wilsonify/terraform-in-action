# Outputs for LocalStack configuration

output "s3_bucket_name_localstack" {
  description = "Name of the S3 bucket created in LocalStack"
  value       = aws_s3_bucket.prod_tf_course_localstack.id
}

output "dns_name_localstack" {
  description = "DNS name of the ELB created in LocalStack"
  value       = module.web_app_localstack.dns_name
}

output "autoscaling_group_name_localstack" {
  description = "Name of the Auto Scaling Group created in LocalStack"
  value       = module.web_app_localstack.autoscaling_group_name
}

output "vpc_id_localstack" {
  description = "ID of the VPC created in LocalStack"
  value       = aws_default_vpc.default_localstack.id
}

output "security_group_id_localstack" {
  description = "ID of the security group created in LocalStack"
  value       = aws_security_group.prod_web_localstack.id
}

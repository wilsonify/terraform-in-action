output "dns_name" {
  value = aws_elb.this.dns_name
}

output "autoscaling_group_name" {
  value = aws_autoscaling_group.this.id
}

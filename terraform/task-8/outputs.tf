output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

output "internet_gateway_id" {
  description = "Internet Gateway ID"
  value       = module.vpc.internet_gateway_id
}

output "nat_gateway_id" {
  description = "NAT Gateway ID"
  value       = module.vpc.nat_gateway_id
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = module.alb.alb_dns_name
}

output "alb_arn" {
  description = "ALB ARN"
  value       = module.alb.alb_arn
}

output "alb_security_group_id" {
  description = "ALB security group ID"
  value       = module.alb.alb_security_group_id
}

output "ec2_security_group_id" {
  description = "EC2 security group ID"
  value       = module.ec2.ec2_security_group_id
}

output "ec2_instance_id" {
  description = "EC2 instance ID (dev only)"
  value       = module.ec2.ec2_instance_id
}

output "autoscaling_group_id" {
  description = "Auto Scaling Group ID (prod/staging only)"
  value       = module.ec2.autoscaling_group_id
}

output "db_instance_endpoint" {
  description = "RDS instance endpoint"
  value       = module.rds.db_instance_endpoint
}

output "db_instance_arn" {
  description = "RDS instance ARN"
  value       = module.rds.db_instance_arn
}

output "db_security_group_id" {
  description = "RDS security group ID"
  value       = module.rds.db_security_group_id
}

output "s3_storage_bucket_name" {
  description = "S3 storage bucket name"
  value       = module.s3_storage.bucket_name
}

output "s3_backups_bucket_name" {
  description = "S3 backups bucket name"
  value       = module.s3_backups.bucket_name
}

output "s3_logs_bucket_name" {
  description = "S3 logs bucket name"
  value       = module.s3_logs.bucket_name
}

output "environment" {
  description = "Current environment"
  value       = var.environment
}

output "project_name" {
  description = "Project name"
  value       = var.project_name
}

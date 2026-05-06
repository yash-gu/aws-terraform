# Staging Environment Configuration

aws_region = "us-east-1"
project_name = "myapp"
environment = "staging"

# VPC Configuration
vpc_cidr = "10.1.0.0/16"
public_subnet_cidrs = ["10.1.1.0/24", "10.1.2.0/24"]
private_subnet_cidrs = ["10.1.10.0/24", "10.1.20.0/24"]
availability_zones = ["us-east-1a", "us-east-1b"]

# EC2 Configuration
instance_type = "t3.small"
key_name = "myapp-staging-key"
enable_autoscaling = true  # Auto scaling for staging
min_size = 2
max_size = 4
desired_capacity = 2

# RDS Configuration
engine = "mysql"
engine_version = "8.0"
instance_class = "db.t3.small"
allocated_storage = 100
db_name = "myapp_staging"
username = "admin"
password = "StagingPassword123!"
backup_retention_period = 14
deletion_protection = true

# S3 Configuration
versioning_enabled = true
lifecycle_enabled = true
transition_days = 60
expiration_days = 180

# Common Tags
tags = {
  Environment = "staging"
  Project = "myapp"
  ManagedBy = "Terraform"
}

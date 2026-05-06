# Development Environment Configuration

aws_region = "us-east-1"
project_name = "myapp"
environment = "dev"

# VPC Configuration
vpc_cidr = "10.0.0.0/16"
public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.20.0/24"]
availability_zones = ["us-east-1a", "us-east-1b"]

# EC2 Configuration
instance_type = "t3.micro"
key_name = "myapp-dev-key"
enable_autoscaling = false  # Single instance for dev
min_size = 1
max_size = 1
desired_capacity = 1

# RDS Configuration
engine = "mysql"
engine_version = "8.0"
instance_class = "db.t3.micro"
allocated_storage = 20
db_name = "myapp_dev"
username = "admin"
password = "DevPassword123!"
backup_retention_period = 7
deletion_protection = false  # Allow deletion in dev

# S3 Configuration
versioning_enabled = true
lifecycle_enabled = true
transition_days = 30
expiration_days = 90

# Common Tags
tags = {
  Environment = "dev"
  Project = "myapp"
  ManagedBy = "Terraform"
}

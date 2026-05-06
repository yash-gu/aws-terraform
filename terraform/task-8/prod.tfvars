# Production Environment Configuration

aws_region = "us-east-1"
project_name = "myapp"
environment = "prod"

# VPC Configuration
vpc_cidr = "10.2.0.0/16"
public_subnet_cidrs = ["10.2.1.0/24", "10.2.2.0/24"]
private_subnet_cidrs = ["10.2.10.0/24", "10.2.20.0/24"]
availability_zones = ["us-east-1a", "us-east-1b"]

# EC2 Configuration
instance_type = "t3.medium"
key_name = "myapp-prod-key"
enable_autoscaling = true  # Auto scaling for prod
min_size = 2
max_size = 5
desired_capacity = 3

# RDS Configuration
engine = "mysql"
engine_version = "8.0"
instance_class = "db.t3.medium"
allocated_storage = 100
db_name = "myapp_prod"
username = "admin"
password = "ProdPassword123!"
backup_retention_period = 30
deletion_protection = true  # Prevent DB deletion in prod

# S3 Configuration
versioning_enabled = true
lifecycle_enabled = true
transition_days = 90
expiration_days = 365

# Common Tags
tags = {
  Environment = "prod"
  Project = "myapp"
  ManagedBy = "Terraform"
}

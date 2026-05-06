# Define environment-specific variables
locals {
  # Load environment-specific configuration
  env_vars = fileexists("${path.module}/${var.environment}.tfvars") ? 
    file("${path.module}/${var.environment}.tfvars") : {}
}

# VPC Module
module "vpc" {
  source = "./modules/vpc"
  
  providers = {
    aws = aws
  }
  
  project_name         = var.project_name
  environment         = var.environment
  region             = var.aws_region
  vpc_cidr           = lookup(local.env_vars, "vpc_cidr", "10.0.0.0/16")
  public_subnet_cidrs = lookup(local.env_vars, "public_subnet_cidrs", ["10.0.1.0/24", "10.0.2.0/24"])
  private_subnet_cidrs = lookup(local.env_vars, "private_subnet_cidrs", ["10.0.10.0/24", "10.0.20.0/24"])
  availability_zones   = lookup(local.env_vars, "availability_zones", ["us-east-1a", "us-east-1b"])
  
  tags = merge(
    var.tags,
    {
      Environment = var.environment
      Project = var.project_name
    }
  )
}

# EC2 Module
module "ec2" {
  source = "./modules/ec2"
  
  providers = {
    aws = aws
  }
  
  project_name           = var.project_name
  environment           = var.environment
  region               = var.aws_region
  instance_type         = lookup(local.env_vars, "instance_type", "t3.micro")
  key_name             = lookup(local.env_vars, "key_name", "myapp-key")
  vpc_id               = module.vpc.vpc_id
  private_subnet_ids    = module.vpc.private_subnet_ids
  alb_security_group_id = module.alb.alb_security_group_id
  db_security_group_id   = module.rds.db_security_group_id
  min_size             = lookup(local.env_vars, "min_size", 2)
  max_size             = lookup(local.env_vars, "max_size", 5)
  desired_capacity     = lookup(local.env_vars, "desired_capacity", 2)
  enable_autoscaling   = lookup(local.env_vars, "enable_autoscaling", var.environment == "prod")
  
  tags = merge(
    var.tags,
    {
      Environment = var.environment
      Project = var.project_name
    }
  )
}

# RDS Module
module "rds" {
  source = "./modules/rds"
  
  providers = {
    aws = aws
  }
  
  project_name         = var.project_name
  environment         = var.environment
  region             = var.aws_region
  engine             = lookup(local.env_vars, "engine", "mysql")
  engine_version     = lookup(local.env_vars, "engine_version", "8.0")
  instance_class     = lookup(local.env_vars, "instance_class", "db.t3.micro")
  allocated_storage   = lookup(local.env_vars, "allocated_storage", 20)
  db_name            = lookup(local.env_vars, "db_name", "myapp")
  username           = lookup(local.env_vars, "username", "admin")
  password           = lookup(local.env_vars, "password", "changeme123!")
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids  = module.vpc.private_subnet_ids
  ec2_security_group_id = module.ec2.ec2_security_group_id
  backup_retention_period = lookup(local.env_vars, "backup_retention_period", 7)
  deletion_protection   = lookup(local.env_vars, "deletion_protection", var.environment == "prod")
  
  tags = merge(
    var.tags,
    {
      Environment = var.environment
      Project = var.project_name
    }
  )
}

# ALB Module
module "alb" {
  source = "./modules/alb"
  
  providers = {
    aws = aws
  }
  
  project_name        = var.project_name
  environment        = var.environment
  region            = var.aws_region
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  ec2_security_group_id = module.ec2.ec2_security_group_id
  
  tags = merge(
    var.tags,
    {
      Environment = var.environment
      Project = var.project_name
    }
  )
}

# S3 Storage Module
module "s3_storage" {
  source = "./modules/s3"
  
  providers = {
    aws = aws
  }
  
  project_name        = var.project_name
  environment        = var.environment
  region            = var.aws_region
  bucket_suffix     = "storage"
  versioning_enabled = lookup(local.env_vars, "versioning_enabled", true)
  lifecycle_enabled  = lookup(local.env_vars, "lifecycle_enabled", true)
  transition_days    = lookup(local.env_vars, "transition_days", 30)
  expiration_days    = lookup(local.env_vars, "expiration_days", 90)
  
  tags = merge(
    var.tags,
    {
      Environment = var.environment
      Project = var.project_name
    }
  )
}

# S3 Backups Module
module "s3_backups" {
  source = "./modules/s3"
  
  providers = {
    aws = aws
  }
  
  project_name        = var.project_name
  environment        = var.environment
  region            = var.aws_region
  bucket_suffix     = "backups"
  versioning_enabled = lookup(local.env_vars, "versioning_enabled", true)
  lifecycle_enabled  = lookup(local.env_vars, "lifecycle_enabled", true)
  transition_days    = lookup(local.env_vars, "transition_days", 30)
  expiration_days    = lookup(local.env_vars, "expiration_days", 90)
  
  tags = merge(
    var.tags,
    {
      Environment = var.environment
      Project = var.project_name
    }
  )
}

# S3 Logs Module
module "s3_logs" {
  source = "./modules/s3"
  
  providers = {
    aws = aws
  }
  
  project_name        = var.project_name
  environment        = var.environment
  region            = var.aws_region
  bucket_suffix     = "logs"
  versioning_enabled = lookup(local.env_vars, "versioning_enabled", true)
  lifecycle_enabled  = lookup(local.env_vars, "lifecycle_enabled", true)
  transition_days    = lookup(local.env_vars, "transition_days", 30)
  expiration_days    = lookup(local.env_vars, "expiration_days", 90)
  
  tags = merge(
    var.tags,
    {
      Environment = var.environment
      Project = var.project_name
    }
  )
}

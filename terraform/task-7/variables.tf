variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "myapp"
}

variable "environment" {
  description = "Environment name"
  type        = string
  
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "users" {
  description = "IAM users with their environments"
  type = map(object({
    environment = string
    bucket_suffix = string
  }))
  default = {
    "alice" = {
      environment = "dev"
      bucket_suffix = "storage"
    }
    "bob" = {
      environment = "dev"
      bucket_suffix = "backups"
    }
    "charlie" = {
      environment = "staging"
      bucket_suffix = "storage"
    }
    "dave" = {
      environment = "staging"
      bucket_suffix = "backups"
    }
    "eve" = {
      environment = "prod"
      bucket_suffix = "storage"
    }
    "frank" = {
      environment = "prod"
      bucket_suffix = "backups"
    }
    "admin" = {
      environment = "prod"
      bucket_suffix = "storage"
    }
  }
}

variable "s3_bucket_arns" {
  description = "S3 bucket ARNs for each environment"
  type = map(object({
    dev = string
    staging = string
    prod = string
  }))
  default = {
    dev = "arn:aws:s3:::myapp-dev-storage"
    staging = "arn:aws:s3:::myapp-staging-storage"
    prod = "arn:aws:s3:::myapp-prod-storage"
  }
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    ManagedBy = "Terraform"
    Project   = "User-Policies"
  }
}

variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "myapp"
}

variable "environments" {
  description = "List of environments for S3 buckets"
  type        = list(string)
  default     = ["dev", "staging", "prod"]
}

variable "bucket_suffixes" {
  description = "List of bucket suffixes for each environment"
  type        = list(string)
  default     = ["storage", "backups", "logs"]
}

variable "bucket_config" {
  description = "Configuration for S3 buckets including versioning control"
  type = map(object({
    versioning_enabled = bool
    encryption_type   = string
    lifecycle_rules    = list(object({
      id     = string
      status = string
      days   = number
    }))
  }))
  default = {
    dev = {
      versioning_enabled = false  # Versioning disabled for dev
      encryption_type   = "AES256"
      lifecycle_rules = [
        {
          id     = "dev_lifecycle"
          status = "Enabled"
          days   = 30
        }
      ]
    }
    staging = {
      versioning_enabled = true   # Versioning enabled for staging
      encryption_type   = "AES256"
      lifecycle_rules = [
        {
          id     = "staging_lifecycle"
          status = "Enabled"
          days   = 60
        }
      ]
    }
    prod = {
      versioning_enabled = true   # Versioning enabled for prod
      encryption_type   = "AES256"
      lifecycle_rules = [
        {
          id     = "prod_lifecycle"
          status = "Enabled"
          days   = 90
        }
      ]
    }
  }
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    "ManagedBy" = "Terraform"
    "Project"   = "S3-Versioning-Demo"
  }
}

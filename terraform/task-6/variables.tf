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
  description = "List of environments"
  type        = list(string)
  default     = ["dev", "staging", "prod"]
}

variable "bucket_suffixes" {
  description = "List of bucket suffixes for each environment"
  type        = list(string)
  default     = ["storage", "backups", "logs"]
}

variable "environment_roles" {
  description = "IAM roles for each environment"
  type = map(object({
    description = string
    assume_role_policy = string
    permissions = list(object({
      effect    = string
      actions   = list(string)
      resources = list(string)
      condition = optional(object({
        test     = string
        variable = string
        values   = list(string)
      }))
    }))
  }))
  default = {
    dev = {
      description = "Development environment role"
      assume_role_policy = "sts:AssumeRole"
      permissions = [
        {
          effect    = "Allow"
          actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket"]
          resources = ["arn:aws:s3:::myapp-dev-*", "arn:aws:s3:::myapp-dev-*/*"]
        }
      ]
    }
    staging = {
      description = "Staging environment role"
      assume_role_policy = "sts:AssumeRole"
      permissions = [
        {
          effect    = "Allow"
          actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket"]
          resources = ["arn:aws:s3:::myapp-staging-*", "arn:aws:s3:::myapp-staging-*/*"]
        }
      ]
    }
    prod = {
      description = "Production environment role"
      assume_role_policy = "sts:AssumeRole"
      permissions = [
        {
          effect    = "Allow"
          actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket"]
          resources = ["arn:aws:s3:::myapp-prod-*", "arn:aws:s3:::myapp-prod-*/*"]
        },
        {
          effect    = "Deny"
          actions   = ["s3:DeleteObject"]
          resources = ["arn:aws:s3:::myapp-prod-backups", "arn:aws:s3:::myapp-prod-backups/*"]
          condition = {
            test     = "StringNotEquals"
            variable = "aws:RequestedRegion"
            values   = ["us-east-1"]
          }
        }
      ]
    }
  }
}

variable "trusted_entities" {
  description = "Trusted entities that can assume the roles"
  type = map(list(string))
  default = {
    dev = ["arn:aws:iam::123456789012:user/dev-user", "arn:aws:iam::123456789012:role/dev-service"]
    staging = ["arn:aws:iam::123456789012:user/staging-user", "arn:aws:iam::123456789012:role/staging-service"]
    prod = ["arn:aws:iam::123456789012:user/prod-user", "arn:aws:iam::123456789012:role/prod-service"]
  }
}

variable "policy_configurations" {
  description = "Additional policy configurations for each environment"
  type = map(object({
    version = string
    statements = list(object({
      sid = optional(string)
      effect = string
      actions = list(string)
      resources = list(string)
      conditions = optional(list(object({
        test = string
        variable = string
        values = list(string)
      })), [])
    }))
  }))
  default = {
    dev = {
      version = "2012-10-17"
      statements = [
        {
          effect = "Allow"
          actions = ["logs:*", "cloudwatch:*"]
          resources = ["*"]
        }
      ]
    }
    staging = {
      version = "2012-10-17"
      statements = [
        {
          effect = "Allow"
          actions = ["logs:*", "cloudwatch:*"]
          resources = ["*"]
        }
      ]
    }
    prod = {
      version = "2012-10-17"
      statements = [
        {
          effect = "Allow"
          actions = ["logs:*", "cloudwatch:*"]
          resources = ["*"]
        },
        {
          sid = "DenyCrossRegion"
          effect = "Deny"
          actions = ["*"]
          resources = ["*"]
          conditions = [
            {
              test = "StringNotEquals"
              variable = "aws:RequestedRegion"
              values = ["us-east-1"]
            }
          ]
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
    "Project"   = "Dynamic-IAM-Policies"
  }
}

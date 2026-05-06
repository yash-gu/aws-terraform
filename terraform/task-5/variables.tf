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

variable "environment_users" {
  description = "IAM users for each environment"
  type = map(list(string))
  default = {
    dev = [
      "alice.dev",
      "bob.dev", 
      "charlie.dev",
      "admin.dev"
    ]
    staging = [
      "alice.staging",
      "bob.staging",
      "dave.staging",
      "admin.staging"
    ]
    prod = [
      "alice.prod",
      "eve.prod",
      "frank.prod",
      "admin.prod"
    ]
  }
}

variable "common_users" {
  description = "Common users across all environments"
  type        = list(string)
  default     = ["shared.user", "service.account"]
}

variable "user_permissions" {
  description = "Permission levels for users"
  type = map(object({
    groups = list(string)
    policies = list(string)
    tags = map(string)
  }))
  default = {
    "alice.dev" = {
      groups = ["developers"]
      policies = ["ReadOnlyAccess"]
      tags = {
        Role = "Developer"
        Environment = "dev"
      }
    }
    "bob.dev" = {
      groups = ["developers"]
      policies = ["ReadOnlyAccess"]
      tags = {
        Role = "Developer"
        Environment = "dev"
      }
    }
    "charlie.dev" = {
      groups = ["testers"]
      policies = ["AmazonS3ReadOnlyAccess"]
      tags = {
        Role = "Tester"
        Environment = "dev"
      }
    }
    "admin.dev" = {
      groups = ["administrators"]
      policies = ["AdministratorAccess"]
      tags = {
        Role = "Administrator"
        Environment = "dev"
      }
    }
    "alice.staging" = {
      groups = ["developers"]
      policies = ["PowerUserAccess"]
      tags = {
        Role = "Developer"
        Environment = "staging"
      }
    }
    "bob.staging" = {
      groups = ["developers"]
      policies = ["PowerUserAccess"]
      tags = {
        Role = "Developer"
        Environment = "staging"
      }
    }
    "dave.staging" = {
      groups = ["testers"]
      policies = ["AmazonS3ReadOnlyAccess", "AmazonEC2ReadOnlyAccess"]
      tags = {
        Role = "Tester"
        Environment = "staging"
      }
    }
    "admin.staging" = {
      groups = ["administrators"]
      policies = ["AdministratorAccess"]
      tags = {
        Role = "Administrator"
        Environment = "staging"
      }
    }
    "alice.prod" = {
      groups = ["developers"]
      policies = ["AmazonS3ReadOnlyAccess", "AmazonEC2ReadOnlyAccess"]
      tags = {
        Role = "Developer"
        Environment = "prod"
      }
    }
    "eve.prod" = {
      groups = ["operators"]
      policies = ["AmazonEC2FullAccess"]
      tags = {
        Role = "Operator"
        Environment = "prod"
      }
    }
    "frank.prod" = {
      groups = ["operators"]
      policies = ["AmazonS3FullAccess"]
      tags = {
        Role = "Operator"
        Environment = "prod"
      }
    }
    "admin.prod" = {
      groups = ["administrators"]
      policies = ["AdministratorAccess"]
      tags = {
        Role = "Administrator"
        Environment = "prod"
      }
    }
    "shared.user" = {
      groups = ["shared"]
      policies = ["ReadOnlyAccess"]
      tags = {
        Role = "Shared"
        Environment = "all"
      }
    }
    "service.account" = {
      groups = ["service"]
      policies = ["AmazonS3ReadOnlyAccess"]
      tags = {
        Role = "Service"
        Environment = "all"
      }
    }
  }
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    "ManagedBy" = "Terraform"
    "Project"   = "IAM-User-Management"
  }
}

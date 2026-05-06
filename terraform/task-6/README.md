# Terraform Dynamic IAM Policies with jsonencode()

This Terraform configuration creates dynamic IAM policies per environment that allow access only to that environment's S3 buckets using `jsonencode()`.

## Overview

The configuration demonstrates advanced Terraform techniques for creating environment-specific IAM policies:

- **Dynamic Policy Generation**: Uses `jsonencode()` to create IAM policies programmatically
- **Environment Isolation**: Each environment can only access its own S3 buckets
- **Flexible Configuration**: Highly configurable policy structures
- **Security Best Practices**: Implements deny-by-default and least-privilege principles

## Environment Configuration

### Environments and Buckets

- **Dev**: myapp-dev-storage, myapp-dev-backups, myapp-dev-logs
- **Staging**: myapp-staging-storage, myapp-staging-backups, myapp-staging-logs
- **Prod**: myapp-prod-storage, myapp-prod-backups, myapp-prod-logs

### Trusted Entities

Each environment has specific trusted entities that can assume the role:
- **Dev**: dev-user, dev-service
- **Staging**: staging-user, staging-service
- **Prod**: prod-user, prod-service

## Key Features

### Dynamic Policy Generation with jsonencode()

```hcl
resource "aws_iam_policy" "environment_policies" {
  for_each = var.environments
  
  name = "${var.project_name}-${each.key}-s3-policy"
  description = "S3 access policy for ${each.key} environment buckets only"
  
  # Dynamic policy generation using jsonencode()
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      # Allow S3 access to environment-specific buckets only
      {
        Sid = "AllowS3AccessToEnvironmentBuckets"
        Effect = "Allow"
        Action = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket"]
        Resource = local.environment_bucket_arns_flat[each.key]
      },
      # Deny access to other environment buckets
      {
        Sid = "DenyAccessToOtherEnvironmentBuckets"
        Effect = "Deny"
        Action = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket"]
        Resource = flatten([
          for other_env in var.environments :
          local.environment_bucket_arns_flat[other_env]
          if other_env != each.key
        ])
      }
    ]
  })
}
```

### Environment-Specific Bucket Access

Each environment's policy includes:

1. **Allow Statement**: Access to own environment's buckets only
2. **Deny Statement**: Explicit denial to other environments' buckets
3. **Logging Permissions**: CloudWatch and Logs access for monitoring

### Dynamic Role Assumption

```hcl
resource "aws_iam_role" "environment_roles" {
  for_each = var.environments
  
  # Dynamic assume role policy using jsonencode()
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = var.trusted_entities[each.key]
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "sts:ExternalId" = "${var.project_name}-${each.key}-external-id"
          }
        }
      }
    ]
  })
}
```

### Custom Policy Configurations

The configuration supports complex policy structures:

```hcl
variable "policy_configurations" {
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
    prod = {
      version = "2012-10-17"
      statements = [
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
```

### Bucket-Level Fine-Grained Permissions

Additional policies provide granular control:

- **Storage Buckets**: Full S3 access
- **Backup Buckets**: Read-only access
- **Log Buckets**: Write-only access for application logs

## Usage

### Prerequisites

1. AWS CLI configured with appropriate permissions
2. Terraform installed

### Deployment

1. **Initialize Terraform**:
   ```bash
   cd terraform/task-6
   terraform init
   ```

2. **Plan the Deployment**:
   ```bash
   terraform plan
   ```

3. **Apply the Configuration**:
   ```bash
   terraform apply
   ```

### Customization

#### Add New Environment
```hcl
variable "environments" {
  default = ["dev", "staging", "prod", "qa"]  # Add QA
}

variable "trusted_entities" {
  default = {
    # ... existing environments
    qa = ["arn:aws:iam::123456789012:user/qa-user"]
  }
}

variable "policy_configurations" {
  default = {
    # ... existing environments
    qa = {
      version = "2012-10-17"
      statements = [
        {
          effect = "Allow"
          actions = ["s3:*"]
          resources = ["arn:aws:s3:::myapp-qa-*", "arn:aws:s3:::myapp-qa-*/*"]
        }
      ]
    }
  }
}
```

#### Modify Policy Permissions
```hcl
variable "environment_roles" {
  default = {
    prod = {
      description = "Production environment role"
      permissions = [
        {
          effect = "Allow"
          actions = ["s3:GetObject", "s3:PutObject"]
          resources = ["arn:aws:s3:::myapp-prod-*", "arn:aws:s3:::myapp-prod-*/*"]
        },
        {
          effect = "Deny"
          actions = ["s3:DeleteObject"]
          resources = ["arn:aws:s3:::myapp-prod-backups", "arn:aws:s3:::myapp-prod-backups/*"]
          condition = {
            test = "StringNotEquals"
            variable = "aws:RequestedRegion"
            values = ["us-east-1"]
          }
        }
      ]
    }
  }
}
```

## Security Features

- ✅ **Environment Isolation**: Each environment can only access its own buckets
- ✅ **Explicit Denials**: Explicit deny statements for other environments
- ✅ **Least Privilege**: Minimal required permissions per role
- ✅ **External ID**: Additional security for role assumption
- ✅ **Conditional Access**: Region-based and resource-based conditions

## Outputs

After deployment, you'll get detailed outputs for:

- **environment_policies**: Environment-specific S3 policies with JSON documents
- **custom_environment_policies**: Additional custom policies
- **environment_roles**: IAM roles with assume role policies
- **environment_instance_profiles**: Instance profiles for EC2 integration
- **bucket_level_policies**: Fine-grained bucket permissions
- **environment_buckets**: Bucket names for each environment
- **policy_examples**: Example policy documents for reference
- **role_assume_examples**: AWS CLI commands for role assumption

## Example Output

```hcl
environment_policies = {
  "dev" = {
    name = "myapp-dev-s3-policy"
    arn = "arn:aws:iam::123456789012:policy/myapp-dev-s3-policy"
    policy_document = {
      Version = "2012-10-17"
      Statement = [
        {
          Sid = "AllowS3AccessToEnvironmentBuckets"
          Effect = "Allow"
          Action = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket"]
          Resource = ["arn:aws:s3:::myapp-dev-storage", "arn:aws:s3:::myapp-dev-storage/*", ...]
        },
        {
          Sid = "DenyAccessToOtherEnvironmentBuckets"
          Effect = "Deny"
          Action = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket"]
          Resource = ["arn:aws:s3:::myapp-staging-*", "arn:aws:s3:::myapp-prod-*", ...]
        }
      ]
    }
  }
}

role_assume_examples = {
  "dev_assume_command" = "aws sts assume-role --role-arn arn:aws:iam::123456789012:role/myapp-dev-role --role-session-name dev-session --external-id myapp-dev-external-id"
}
```

## Advanced Features

### Dynamic Policy Generation
The `jsonencode()` function allows for:
- Complex conditional logic
- Dynamic resource ARN generation
- Policy template creation
- Environment-specific customization

### Multi-Level Security
- **Role Level**: Who can assume the role
- **Policy Level**: What the role can do
- **Resource Level**: Specific resources accessible
- **Condition Level**: When access is allowed

### Integration Points
- **Instance Profiles**: Direct EC2 integration
- **Cross-Account**: Configurable trusted entities
- **Service Accounts**: Automated service integration

## Important Notes

- **Policy Validation**: All policies are automatically validated by AWS
- **JSON Encoding**: `jsonencode()` ensures valid JSON structure
- **Resource ARNs**: Dynamically generated based on environment configuration
- **Security**: Explicit deny statements take precedence over allow statements
- **External IDs**: Provide additional security layer for role assumption

## Cleanup

To destroy all created resources:
```bash
terraform destroy
```

**Warning**: This will delete all IAM policies, roles, and instance profiles. Ensure you have backup of any critical configurations.

# Terraform S3 Buckets with Conditional Versioning

This Terraform configuration creates multiple S3 buckets across different environments using `for_each` and enables versioning conditionally using `aws_s3_bucket_versioning`.

## Overview

The configuration creates S3 buckets with the naming convention: `myapp-<env>-<bucket_suffix>`

### Versioning Configuration

- **Dev Environment**: Versioning **DISABLED** (cost optimization for development)
- **Staging Environment**: Versioning **ENABLED** (testing with versioning)
- **Prod Environment**: Versioning **ENABLED** (data protection for production)

### Default Configuration

- **Environments**: dev, staging, prod
- **Bucket Suffixes**: storage, backups, logs
- **Total Buckets Created**: 9 (3 environments × 3 bucket types)

### Bucket Naming Examples

- `myapp-dev-storage` (No versioning)
- `myapp-dev-backups` (No versioning)
- `myapp-dev-logs` (No versioning)
- `myapp-staging-storage` (Versioning enabled)
- `myapp-staging-backups` (Versioning enabled)
- `myapp-staging-logs` (Versioning enabled)
- `myapp-prod-storage` (Versioning enabled)
- `myapp-prod-backups` (Versioning enabled)
- `myapp-prod-logs` (Versioning enabled)

## Key Features

### Conditional Versioning Implementation

The `aws_s3_bucket_versioning` resource is created **only** when `versioning_enabled = true`:

```hcl
resource "aws_s3_bucket_versioning" "app_buckets" {
  for_each = {
    for k, bucket in aws_s3_bucket.app_buckets :
    k => bucket
    if local.flattened_buckets[k].config.versioning_enabled == true  # Conditional creation
  }
  
  bucket = each.value.id
  versioning_configuration {
    status = "Enabled"
  }
}
```

### Security Features
- ✅ Server-side encryption (AES256)
- ✅ Public access block enabled
- ✅ Conditional versioning based on environment
- ✅ Bucket logging (to dedicated logs bucket)

### Lifecycle Management with Versioning Awareness

For buckets **with versioning**:
- Objects transition to Standard-IA after configured days
- **Non-current versions** expire after additional 15 days
- Current objects expire after configured days + 30 days

For buckets **without versioning**:
- Objects transition to Standard-IA after configured days
- Objects expire after configured days + 30 days

## Usage

### Prerequisites

1. AWS CLI configured with appropriate permissions
2. Terraform installed

### Deployment

1. **Initialize Terraform**:
   ```bash
   cd terraform/task-3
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

#### Enable/Disable Versioning per Environment
```hcl
variable "bucket_config" {
  default = {
    dev = {
      versioning_enabled = true   # Enable for dev
      # ... other config
    }
    staging = {
      versioning_enabled = false  # Disable for staging
      # ... other config
    }
    prod = {
      versioning_enabled = true    # Keep enabled for prod
      # ... other config
    }
  }
}
```

#### Add New Environments
```hcl
variable "environments" {
  default = ["dev", "staging", "prod", "qa"]  # Add QA environment
}

variable "bucket_config" {
  default = {
    # ... existing environments
    qa = {
      versioning_enabled = true  # Configure versioning for QA
      encryption_type   = "AES256"
      lifecycle_rules = [
        {
          id     = "qa_lifecycle"
          status = "Enabled"
          days   = 45
        }
      ]
    }
  }
}
```

## Outputs

After deployment, you'll get detailed outputs for:

- **s3_buckets**: Complete map of all bucket information with versioning status
- **s3_bucket_names**: List of all bucket names
- **s3_bucket_arns**: List of all bucket ARNs
- **versioned_buckets**: Only buckets with versioning enabled
- **non_versioned_buckets**: Only buckets without versioning
- **dev_buckets**: Development environment buckets with versioning info
- **staging_buckets**: Staging environment buckets with versioning info
- **prod_buckets**: Production environment buckets with versioning info
- **versioning_configuration**: Detailed versioning configuration for all buckets

## Example Output

```hcl
versioned_buckets = {
  "staging-storage" = "myapp-staging-storage"
  "staging-backups" = "myapp-staging-backups"
  "staging-logs"    = "myapp-staging-logs"
  "prod-storage"    = "myapp-prod-storage"
  "prod-backups"    = "myapp-prod-backups"
  "prod-logs"       = "myapp-prod-logs"
}

non_versioned_buckets = {
  "dev-storage" = "myapp-dev-storage"
  "dev-backups" = "myapp-dev-backups"
  "dev-logs"    = "myapp-dev-logs"
}
```

## Advanced Features

### Conditional Lifecycle Rules
The lifecycle configuration automatically adjusts based on versioning status:

```hcl
dynamic "noncurrent_version_expiration" {
  for_each = local.flattened_buckets[each.key].config.versioning_enabled ? [1] : []
  content {
    noncurrent_days = rule.value.days + 15
  }
}
```

### Cost Optimization
- Development buckets have versioning disabled to reduce costs
- Production and staging buckets have versioning enabled for data protection
- Lifecycle rules ensure efficient storage management

## Cleanup

To destroy all created resources:
```bash
terraform destroy
```

## Important Notes

- **Versioning is irreversible** once enabled for a bucket
- **Conditional creation** means `aws_s3_bucket_versioning` resources only exist for buckets where `versioning_enabled = true`
- **Non-current version expiration** helps control costs for versioned buckets
- **Public access is blocked** by default for security
- All buckets follow AWS security best practices

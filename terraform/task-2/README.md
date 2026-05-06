# Terraform S3 Buckets with for_each

This Terraform configuration creates multiple S3 buckets across different environments using the `for_each` meta-argument.

## Overview

The configuration creates S3 buckets with the naming convention: `myapp-<env>-<bucket_suffix>`

### Default Configuration

- **Environments**: dev, staging, prod
- **Bucket Suffixes**: storage, backups, logs
- **Total Buckets Created**: 9 (3 environments × 3 bucket types)

### Bucket Naming Examples

- `myapp-dev-storage`
- `myapp-dev-backups`
- `myapp-dev-logs`
- `myapp-staging-storage`
- `myapp-staging-backups`
- `myapp-staging-logs`
- `myapp-prod-storage`
- `myapp-prod-backups`
- `myapp-prod-logs`

## Features

### Security
- ✅ Server-side encryption (AES256)
- ✅ Public access block enabled
- ✅ Versioning enabled
- ✅ Bucket logging (to dedicated logs bucket)

### Lifecycle Management
- **Dev**: Objects transition to Standard-IA after 30 days, expire after 60 days
- **Staging**: Objects transition to Standard-IA after 60 days, expire after 90 days
- **Prod**: Objects transition to Standard-IA after 90 days, expire after 120 days

## Usage

### Prerequisites

1. AWS CLI configured with appropriate permissions
2. Terraform installed

### Deployment

1. **Initialize Terraform**:
   ```bash
   cd terraform/task-2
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

You can customize the configuration by modifying the variables:

#### Change Environments
```hcl
variable "environments" {
  type    = list(string)
  default = ["dev", "staging", "prod", "qa"]  # Add QA environment
}
```

#### Change Bucket Suffixes
```hcl
variable "bucket_suffixes" {
  type    = list(string)
  default = ["storage", "backups", "logs", "archives"]  # Add archives bucket
}
```

#### Modify Project Name
```hcl
variable "project_name" {
  type    = string
  default = "mynewapp"  # Changes to "mynewapp-dev-storage", etc.
}
```

## Outputs

After deployment, you'll get detailed outputs for:

- **s3_buckets**: Complete map of all bucket information
- **s3_bucket_names**: List of all bucket names
- **s3_bucket_arns**: List of all bucket ARNs
- **dev_buckets**: Only development environment buckets
- **staging_buckets**: Only staging environment buckets
- **prod_buckets**: Only production environment buckets
- **storage_buckets**: Only storage-type buckets
- **backup_buckets**: Only backup-type buckets
- **log_buckets**: Only log-type buckets

## Example Output

```hcl
s3_buckets = {
  "dev-storage" = {
    name        = "myapp-dev-storage"
    arn         = "arn:aws:s3:::myapp-dev-storage"
    region      = "us-east-1"
    environment = "dev"
    suffix      = "storage"
  }
  # ... more buckets
}
```

## Advanced Usage

### Adding New Environments
Simply add to the `environments` list and Terraform will automatically create the new buckets.

### Adding New Bucket Types
Add to the `bucket_suffixes` list and new buckets will be created for all environments.

### Environment-Specific Configuration
Modify the `bucket_config` variable to set different lifecycle rules, encryption, or versioning per environment.

## Cleanup

To destroy all created resources:
```bash
terraform destroy
```

## Notes

- Bucket names must be globally unique across AWS
- The configuration uses `for_each` to efficiently create multiple resources
- All buckets follow AWS security best practices
- Logging is configured to use the dedicated logs bucket for each environment

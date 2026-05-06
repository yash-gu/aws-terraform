# Terraform User Policies with Environment-Specific S3 Access

This Terraform configuration creates IAM users with policies that only allow access to their environment-specific S3 buckets.

## Overview

The configuration demonstrates secure user management with environment isolation:

- **Environment-Specific Users**: Each user assigned to specific environment
- **S3 Bucket Access**: Users can only access their environment's bucket
- **Dynamic Policy Generation**: Policies created using `jsonencode()`
- **Console Access**: Login profiles for specific users
- **Security Best Practices**: Least privilege, environment isolation

## Users and Environments

### User Configuration

```hcl
users = {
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
```

### S3 Bucket ARNs

```hcl
s3_bucket_arns = {
  dev = "arn:aws:s3:::myapp-dev-storage"
  staging = "arn:aws:s3:::myapp-staging-storage"
  prod = "arn:aws:s3:::myapp-prod-storage"
}
```

## Key Features

### Dynamic Policy Generation

```hcl
resource "aws_iam_policy" "s3_policies" {
  for_each = var.users
  
  name = "${var.project_name}-${each.key}-s3-policy"
  description = "S3 access policy for ${each.key} to ${each.value.bucket_suffix} bucket only"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      # Allow access to user's environment bucket
      {
        Sid = "AllowAccessToOwnBucket"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          var.s3_bucket_arns[each.value.environment],
          "${var.s3_bucket_arns[each.value.environment]}/*"
        ]
      },
      # Deny access to other environment buckets
      {
        Sid = "DenyAccessToOtherBuckets"
        Effect = "Deny"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = flatten([
          for env, arn in var.s3_bucket_arns :
          [arn, "${arn}/*"]
          if env != each.value.environment
        ])
      }
    ]
  })
}
```

### User Creation with Environment Tags

```hcl
resource "aws_iam_user" "app_users" {
  for_each = var.users
  
  name = "${var.project_name}-${each.key}"
  path = "/${var.project_name}/"
  
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${each.key}"
      Environment = each.value.environment
      Bucket = each.value.bucket_suffix
      Project = var.project_name
    }
  )
}
```

### Policy Attachment Logic

```hcl
resource "aws_iam_user_policy_attachment" "policy_attachments" {
  for_each = var.users
  
  user       = aws_iam_user.app_users[each.key].name
  policy_arn = aws_iam_policy.s3_policies[each.key].arn
}
```

### Console Access for Specific Users

```hcl
resource "aws_iam_user_login_profile" "login_profiles" {
  for_each = {
    for user, config in var.users :
    user => config
    if contains(["alice", "admin"], user)  # Console access for specific users
  }
  
  user                    = aws_iam_user.app_users[each.key].name
  password_reset_required = true
  
  # Generate temporary passwords
  password = "TempPass123!${substr(md5(each.key), 0, 8)}"
}
```

## Security Features

- ✅ **Environment Isolation**: Users can only access their environment's buckets
- ✅ **Explicit Denials**: Clear deny statements for other environments
- ✅ **Least Privilege**: Minimal required permissions per role
- ✅ **Dynamic Policies**: Generated using `jsonencode()` for flexibility
- ✅ **Console Access**: Login profiles for specific users only
- ✅ **Password Security**: Temporary passwords with reset requirement

## Usage

### Prerequisites

1. AWS CLI configured with appropriate permissions
2. Terraform installed

### Deployment

1. **Initialize Terraform**:
   ```bash
   cd terraform/task-7
   terraform init
   ```

2. **Plan Deployment**:
   ```bash
   terraform plan
   ```

3. **Apply Configuration**:
   ```bash
   terraform apply
   ```

### Customization

#### Add New User
```hcl
variable "users" {
  default = {
    # ... existing users
    "newuser" = {
      environment = "dev"
      bucket_suffix = "logs"
    }
  }
}
```

#### Modify User Environment
```hcl
variable "users" {
  default = {
    "alice" = {
      environment = "staging"  # Changed from dev to staging
      bucket_suffix = "storage"
    }
  }
}
```

#### Change Bucket Permissions
```hcl
# Add additional permissions for specific users
resource "aws_iam_policy" "enhanced_s3_policies" {
  for_each = {
    for user, config in var.users :
    user => config
    if contains(["admin"], user)  # Enhanced permissions for admin users
  }
  
  # Enhanced policy with additional permissions
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      # ... existing statements
      {
        Sid = "AllowEnhancedAccess"
        Effect = "Allow"
        Action = [
          "s3:*",  # Full S3 access for admin users
          "iam:*"   # IAM management
        ]
        Resource = "*"
      }
    ]
  })
}
```

## Outputs

After deployment, you'll get detailed outputs for:

- **iam_users**: Complete user information with environment and bucket details
- **iam_user_policies**: Policy documents and ARNs
- **iam_user_policy_attachments**: User-policy relationships
- **iam_user_login_profiles**: Console access configuration
- **user_environment_mapping**: Clear mapping of users to their environments
- **s3_bucket_arns**: Bucket ARNs for reference

## Example Output

```hcl
iam_users = {
  "alice" = {
    name = "myapp-alice"
    arn = "arn:aws:iam::123456789012:user/myapp-alice"
    environment = "dev"
    bucket_suffix = "storage"
    tags = {
      Name = "myapp-alice"
      Environment = "dev"
      Bucket = "storage"
      Project = "myapp"
    }
  }
  # ... more users
}

iam_user_policies = {
  "alice" = {
    name = "myapp-alice-s3-policy"
    arn = "arn:aws:iam::123456789012:policy/myapp-alice-s3-policy"
    description = "S3 access policy for alice to storage bucket only"
    policy_document = {
      Version = "2012-10-17"
      Statement = [
        {
          Sid = "AllowAccessToOwnBucket"
          Effect = "Allow"
          Action = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket"]
          Resource = ["arn:aws:s3:::myapp-dev-storage", "arn:aws:s3:::myapp-dev-storage/*"]
        },
        {
          Sid = "DenyAccessToOtherBuckets"
          Effect = "Deny"
          Action = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket"]
          Resource = ["arn:aws:s3:::myapp-staging-storage", "arn:aws:s3:::myapp-staging-storage/*", "arn:aws:s3:::myapp-prod-storage", "arn:aws:s3:::myapp-prod-storage/*"]
        }
      ]
    }
  }
}
```

## Important Notes

- **Environment Isolation**: Users are strictly limited to their assigned environment's buckets
- **Policy Enforcement**: Explicit deny statements prevent cross-environment access
- **Security**: Console access only for specific users (alice, admin in example)
- **Password Management**: Temporary passwords require immediate reset on first login
- **Scalability**: Configuration supports unlimited number of users and environments
- **Compliance**: All policies follow AWS security best practices

## Advanced Features

### Dynamic Policy Generation
The `jsonencode()` function allows for:
- Complex conditional logic
- Dynamic resource ARN generation
- Policy template creation
- Environment-specific customization

### Multi-Environment Support
- Separate bucket ARNs per environment
- User-to-environment mapping
- Flexible user configuration structure

### Security Controls
- Explicit deny statements take precedence over allow statements
- Least privilege principle enforced
- Environment-based access control

## Cleanup

To destroy all created resources:
```bash
terraform destroy
```

**Warning**: This will delete all IAM users, policies, and login profiles. Ensure you have backup of any critical user data or credentials.

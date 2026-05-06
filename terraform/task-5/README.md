# Terraform IAM Users with Deduplication

This Terraform configuration creates IAM users for multiple environments, combines user lists, and removes duplicates using `for_each`.

## Overview

The configuration creates IAM users across different environments with the following features:

- **User List Combination**: Combines users from all environments plus common users
- **Duplicate Removal**: Automatically removes duplicate usernames using `toset()`
- **Environment-Specific Permissions**: Different permissions per environment
- **Group Management**: Automatically creates and assigns users to groups
- **Policy Attachments**: Attaches appropriate AWS managed policies

## User Configuration

### Environment Users

- **Dev**: alice.dev, bob.dev, charlie.dev, admin.dev
- **Staging**: alice.staging, bob.staging, dave.staging, admin.staging  
- **Prod**: alice.prod, eve.prod, frank.prod, admin.prod

### Common Users
- shared.user (across all environments)
- service.account (service account)

### Total Users After Deduplication: 13 unique users

## Key Features

### User List Combination and Deduplication

```hcl
locals {
  # Combine all environment users and common users
  all_users_list = flatten([
    for env in var.environments : var.environment_users[env]
  ]) + var.common_users
  
  # Remove duplicates by creating a set and converting back to list
  unique_users = toset(local.all_users_list)
}
```

### IAM User Creation with for_each

```hcl
resource "aws_iam_user" "app_users" {
  for_each = local.user_configs  # Uses deduplicated user list
  name     = "${var.project_name}-${each.value.username}"
  path     = "/${var.project_name}/"
  
  tags = merge(
    var.tags,
    each.value.permissions.tags,
    {
      Name = "${var.project_name}-${each.value.username}"
      Username = each.value.username
    }
  )
}
```

### Group Management

Automatically creates IAM groups and assigns users:
- **administrators**: Full admin access
- **developers**: Development permissions
- **testers**: Testing permissions
- **operators**: Operational permissions
- **shared**: Shared user permissions
- **service**: Service account permissions

### Permission Levels

- **Administrators**: AdministratorAccess
- **Developers**: Environment-specific (ReadOnlyAccess for dev, PowerUserAccess for staging, limited for prod)
- **Testers**: AmazonS3ReadOnlyAccess, AmazonEC2ReadOnlyAccess
- **Operators**: AmazonEC2FullAccess, AmazonS3FullAccess
- **Service Accounts**: AmazonS3ReadOnlyAccess

## Usage

### Prerequisites

1. AWS CLI configured with appropriate permissions
2. Terraform installed

### Deployment

1. **Initialize Terraform**:
   ```bash
   cd terraform/task-5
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

#### Add New Users to Environment
```hcl
variable "environment_users" {
  default = {
    dev = [
      "alice.dev",
      "bob.dev", 
      "charlie.dev",
      "admin.dev",
      "newuser.dev"  # Add new user
    ]
    # ... other environments
  }
}
```

#### Add New Environment
```hcl
variable "environments" {
  default = ["dev", "staging", "prod", "qa"]  # Add QA
}

variable "environment_users" {
  default = {
    # ... existing environments
    qa = [
      "alice.qa",
      "bob.qa",
      "admin.qa"
    ]
  }
}
```

#### Customize User Permissions
```hcl
variable "user_permissions" {
  default = {
    "newuser.dev" = {
      groups = ["developers"]
      policies = ["ReadOnlyAccess"]
      tags = {
        Role = "Developer"
        Environment = "dev"
      }
    }
  }
}
```

## Security Features

- ✅ **Password Reset Required**: Console users must reset passwords on first login
- ✅ **Temporary Passwords**: Auto-generated temporary passwords
- ✅ **Access Key Management**: Service accounts get access keys
- ✅ **Group-Based Permissions**: Users inherit permissions from groups
- ✅ **Path Organization**: Users organized under project-specific paths

## Outputs

After deployment, you'll get detailed outputs for:

- **iam_users**: Complete map of all IAM users with details
- **iam_groups**: All IAM groups created
- **user_login_profiles**: Users with console access
- **service_access_keys**: Service account credentials (sensitive)
- **unique_users_count**: Total unique users after deduplication
- **duplicate_users_removed**: Number of duplicates removed
- **users_by_environment**: Users grouped by environment
- **common_users**: Common users across environments
- **custom_policies**: Custom IAM policies created

## Example Output

```hcl
unique_users_count = 13
duplicate_users_removed = 0

iam_users = {
  "alice.dev" = {
    name = "myapp-alice.dev"
    arn = "arn:aws:iam::123456789012:user/myapp/alice.dev"
    role = "Developer"
    environment = "dev"
  }
  # ... more users
}

users_by_environment = {
  "dev" = [
    {
      username = "alice.dev"
      iam_name = "myapp-alice.dev"
      permissions = { groups = ["developers"], policies = ["ReadOnlyAccess"] }
    }
    # ... more dev users
  ]
}
```

## Advanced Features

### Custom IAM Policies
The configuration creates custom policies for specific needs:
- **developer-s3-policy**: S3 access for developers
- **operator-ec2-policy**: EC2 management for operators

### Console Access
Users in `administrators` and `developers` groups get console access with temporary passwords.

### Service Accounts
Users in `service` group automatically get access keys for programmatic access.

## Important Notes

- **User Naming**: All users are prefixed with project name: `myapp-username`
- **Duplicate Handling**: Automatically removes duplicate usernames across environments
- **Password Security**: Temporary passwords require immediate reset
- **Access Keys**: Service account access keys are marked as sensitive in outputs
- **Group Inheritance**: Users inherit permissions from assigned groups

## Cleanup

To destroy all created resources:
```bash
terraform destroy
```

**Warning**: This will delete all IAM users, groups, and policies. Ensure you have backup of any critical access keys or configurations.

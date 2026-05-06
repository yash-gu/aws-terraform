# Combine user lists from all environments and remove duplicates
locals {
  # Combine all environment users and common users
  all_users_list = flatten([
    for env in var.environments : var.environment_users[env]
  ]) + var.common_users
  
  # Remove duplicates by creating a set and converting back to list
  unique_users = toset(local.all_users_list)
  
  # Create a map of user configurations for for_each
  user_configs = {
    for user in local.unique_users : user => {
      username = user
      permissions = lookup(var.user_permissions, user, {
        groups = ["default"]
        policies = ["ReadOnlyAccess"]
        tags = {
          Role = "User"
          Environment = "unknown"
        }
      })
    }
  }
  
  # Extract all unique groups from user permissions
  all_groups = toset(flatten([
    for user, config in local.user_configs : config.permissions.groups
  ]))
}

# IAM Groups
resource "aws_iam_group" "app_groups" {
  for_each = local.all_groups
  name     = "${var.project_name}-${each.key}"
  path     = "/${var.project_name}/"
}

# IAM Users using for_each with deduplicated list
resource "aws_iam_user" "app_users" {
  for_each = local.user_configs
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

# IAM User Group Memberships
resource "aws_iam_user_group_membership" "user_groups" {
  for_each = local.user_configs
  
  user   = aws_iam_user.app_users[each.key].name
  groups = [
    for group in each.value.permissions.groups : 
    aws_iam_group.app_groups[group].name
  ]
}

# IAM User Policy Attachments
resource "aws_iam_user_policy_attachment" "user_policies" {
  for_each = {
    for user, config in local.user_configs :
    user => config.permissions.policies
  }
  
  user       = aws_iam_user.app_users[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/${each.value}"
}

# IAM Group Policy Attachments (for group-level policies)
resource "aws_iam_group_policy_attachment" "group_policies" {
  for_each = {
    for group in local.all_groups : group => []
  }
  
  group      = aws_iam_group.app_groups[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"  # Basic read access for all groups
}

# Create login profiles for users who need console access
resource "aws_iam_user_login_profile" "user_login_profiles" {
  for_each = {
    for user, config in local.user_configs :
    user => config
    if contains(config.permissions.groups, "administrators") || 
       contains(config.permissions.groups, "developers")
  }
  
  user                    = aws_iam_user.app_users[each.key].name
  password_reset_required = true
  
  # Generate a random password
  password = "TempPassword123!${substr(md5(each.key), 0, 8)}"
}

# Create access keys for service accounts
resource "aws_iam_access_key" "service_access_keys" {
  for_each = {
    for user, config in local.user_configs :
    user => config
    if contains(config.permissions.groups, "service")
  }
  
  user = aws_iam_user.app_users[each.key].name
}

# Custom IAM Policies for specific needs
resource "aws_iam_policy" "custom_policies" {
  for_each = {
    "developer-s3-policy" = {
      description = "Developer S3 access policy"
      policy = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Effect = "Allow"
            Action = [
              "s3:GetObject",
              "s3:PutObject",
              "s3:DeleteObject",
              "s3:ListBucket"
            ]
            Resource = [
              "arn:aws:s3:::${var.project_name}-*",
              "arn:aws:s3:::${var.project_name}-*/*"
            ]
          }
        ]
      })
    }
    "operator-ec2-policy" = {
      description = "Operator EC2 access policy"
      policy = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Effect = "Allow"
            Action = [
              "ec2:DescribeInstances",
              "ec2:StartInstances",
              "ec2:StopInstances",
              "ec2:RebootInstances"
            ]
            Resource = "*"
          }
        ]
      })
    }
  }
  
  name        = "${var.project_name}-${each.key}"
  description = each.value.description
  policy      = each.value.policy
  
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${each.key}"
      Type = "Custom Policy"
    }
  )
}

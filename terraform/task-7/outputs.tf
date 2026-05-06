output "iam_users" {
  description = "IAM users created"
  value = {
    for user, config in var.users :
    user => {
      name     = aws_iam_user.app_users[user].name
      arn      = aws_iam_user.app_users[user].arn
      environment = config.environment
      bucket_suffix = config.bucket_suffix
      path     = aws_iam_user.app_users[user].path
      tags     = aws_iam_user.app_users[user].tags
    }
  }
}

output "iam_user_policies" {
  description = "IAM policies created"
  value = {
    for user, policy in aws_iam_policy.s3_policies :
    user => {
      name     = policy.name
      arn      = policy.arn
      description = policy.description
      policy_document = policy.policy
    }
  }
}

output "iam_user_policy_attachments" {
  description = "IAM policy attachments"
  value = {
    for attachment in aws_iam_user_policy_attachment.policy_attachments :
    attachment => {
      user_name = aws_iam_user.app_users[attachment.user].name
      policy_arn = attachment.policy_arn
    }
  }
}

output "iam_user_login_profiles" {
  description = "IAM user login profiles for console access"
  value = {
    for profile in aws_iam_user_login_profile.login_profiles :
    profile => {
      user_name = profile.user
      password_reset_required = profile.password_reset_required
    }
  }
}

output "user_environment_mapping" {
  description = "Mapping of users to their environments and buckets"
  value = {
    for user, config in var.users :
    user => {
      environment = config.environment
      bucket_suffix = config.bucket_suffix
      bucket_arn = var.s3_bucket_arns[config.environment]
    }
  }
}

output "s3_bucket_arns" {
  description = "S3 bucket ARNs for each environment"
  value       = var.s3_bucket_arns
}

output "project_name" {
  description = "Project name"
  value       = var.project_name
}

output "environment" {
  description = "Current environment"
  value       = var.environment
}

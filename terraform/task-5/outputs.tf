output "iam_users" {
  description = "Map of all IAM users created"
  value = {
    for user, config in aws_iam_user.app_users :
    user => {
      name     = config.name
      arn      = config.arn
      path     = config.path
      tags     = config.tags
      username = config.tags["Username"]
      role     = config.tags["Role"]
      environment = config.tags["Environment"]
    }
  }
}

output "iam_groups" {
  description = "Map of all IAM groups created"
  value = {
    for group, config in aws_iam_group.app_groups :
    group => {
      name = config.name
      arn  = config.arn
      path = config.path
    }
  }
}

output "user_login_profiles" {
  description = "IAM users with console access"
  value = {
    for user, profile in aws_iam_user_login_profile.user_login_profiles :
    user => {
      user_name = profile.user
      password_reset_required = profile.password_reset_required
    }
  }
}

output "service_access_keys" {
  description = "Service account access keys"
  value = {
    for user, key in aws_iam_access_key.service_access_keys :
    user => {
      user_name = key.user
      access_key_id = key.id
      secret_key = key.secret
      status = key.status
    }
    sensitive = true
  }
}

output "unique_users_count" {
  description = "Total number of unique users after deduplication"
  value = length(local.unique_users)
}

output "duplicate_users_removed" {
  description = "Number of duplicate users removed"
  value = length(local.all_users_list) - length(local.unique_users)
}

output "users_by_environment" {
  description = "Users grouped by environment"
  value = {
    for env in var.environments :
    env => [
      for user in var.environment_users[env] : {
        username = user
        iam_name = "${var.project_name}-${user}"
        permissions = lookup(var.user_permissions, user, {})
      }
    ]
  }
}

output "common_users" {
  description = "Common users across all environments"
  value = [
    for user in var.common_users : {
      username = user
      iam_name = "${var.project_name}-${user}"
      permissions = lookup(var.user_permissions, user, {})
    }
  ]
}

output "custom_policies" {
  description = "Custom IAM policies created"
  value = {
    for policy, config in aws_iam_policy.custom_policies :
    policy => {
      name = config.name
      arn  = config.arn
      description = config.description
    }
  }
}

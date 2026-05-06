output "environment_policies" {
  description = "Environment-specific IAM policies"
  value = {
    for env, policy in aws_iam_policy.environment_policies :
    env => {
      name = policy.name
      arn  = policy.arn
      description = policy.description
      policy_document = policy.policy
    }
  }
}

output "custom_environment_policies" {
  description = "Custom IAM policies for each environment"
  value = {
    for env, policy in aws_iam_policy.custom_environment_policies :
    env => {
      name = policy.name
      arn  = policy.arn
      description = policy.description
      policy_document = policy.policy
    }
  }
}

output "environment_roles" {
  description = "IAM roles for each environment"
  value = {
    for env, role in aws_iam_role.environment_roles :
    env => {
      name = role.name
      arn  = role.arn
      description = role.description
      assume_role_policy = role.assume_role_policy
    }
  }
}

output "environment_instance_profiles" {
  description = "Instance profiles for each environment"
  value = {
    for env, profile in aws_iam_instance_profile.environment_instance_profiles :
    env => {
      name = profile.name
      arn  = profile.arn
      role = profile.role
    }
  }
}

output "bucket_level_policies" {
  description = "Bucket-level IAM policies"
  value = {
    for env, policy in aws_iam_policy.bucket_level_policies :
    env => {
      name = policy.name
      arn  = policy.arn
      description = policy.description
      policy_document = policy.policy
    }
  }
}

output "environment_buckets" {
  description = "S3 buckets for each environment"
  value = local.environment_buckets
}

output "environment_bucket_arns" {
  description = "S3 bucket ARNs for each environment"
  value = local.environment_bucket_arns
}

output "policy_examples" {
  description = "Example policy documents for reference"
  value = {
    dev_s3_policy = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Sid = "AllowS3AccessToDevBuckets"
          Effect = "Allow"
          Action = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket"]
          Resource = local.environment_bucket_arns_flat["dev"]
        },
        {
          Sid = "DenyAccessToOtherBuckets"
          Effect = "Deny"
          Action = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket"]
          Resource = flatten([
            local.environment_bucket_arns_flat["staging"],
            local.environment_bucket_arns_flat["prod"]
          ])
        }
      ]
    })
    prod_deny_cross_region = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Sid = "DenyCrossRegion"
          Effect = "Deny"
          Action = ["*"]
          Resource = ["*"]
          Condition = {
            StringNotEquals = {
              "aws:RequestedRegion" = ["us-east-1"]
            }
          }
        }
      ]
    })
  }
}

output "trusted_entities" {
  description = "Trusted entities for each environment"
  value = var.trusted_entities
}

output "role_assume_examples" {
  description = "Examples of how to assume roles"
  value = {
    dev_assume_command = "aws sts assume-role --role-arn ${aws_iam_role.environment_roles["dev"].arn} --role-session-name dev-session --external-id ${var.project_name}-dev-external-id"
    staging_assume_command = "aws sts assume-role --role-arn ${aws_iam_role.environment_roles["staging"].arn} --role-session-name staging-session --external-id ${var.project_name}-staging-external-id"
    prod_assume_command = "aws sts assume-role --role-arn ${aws_iam_role.environment_roles["prod"].arn} --role-session-name prod-session --external-id ${var.project_name}-prod-external-id"
  }
}

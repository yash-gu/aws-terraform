# Create environment-specific bucket names for dynamic policy generation
locals {
  environment_buckets = {
    for env in var.environments : env => [
      for suffix in var.bucket_suffixes : "${var.project_name}-${env}-${suffix}"
    ]
  }
  
  # Generate S3 bucket ARNs for each environment
  environment_bucket_arns = {
    for env in var.environments : env => [
      for bucket in local.environment_buckets[env] : [
        "arn:aws:s3:::${bucket}",
        "arn:aws:s3:::${bucket}/*"
      ]
    ]
  }
  
  # Flatten ARNs for policy resources
  environment_bucket_arns_flat = {
    for env in var.environments : env => flatten(local.environment_bucket_arns[env])
  }
}

# Dynamic IAM Policies using jsonencode() for each environment
resource "aws_iam_policy" "environment_policies" {
  for_each = var.environments
  
  name        = "${var.project_name}-${each.key}-s3-policy"
  description = "S3 access policy for ${each.key} environment buckets only"
  
  # Dynamic policy generation using jsonencode()
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      # Allow S3 access to environment-specific buckets only
      {
        Sid = "AllowS3AccessToEnvironmentBuckets"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject", 
          "s3:DeleteObject",
          "s3:ListBucket",
          "s3:GetBucketLocation",
          "s3:HeadBucket"
        ]
        Resource = local.environment_bucket_arns_flat[each.key]
      },
      # Deny access to other environment buckets
      {
        Sid = "DenyAccessToOtherEnvironmentBuckets"
        Effect = "Deny"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = flatten([
          for other_env in var.environments :
          local.environment_bucket_arns_flat[other_env]
          if other_env != each.key
        ])
      },
      # Allow logging and monitoring
      {
        Sid = "AllowLoggingAndMonitoring"
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "cloudwatch:PutMetricData",
          "cloudwatch:GetMetricData"
        ]
        Resource = "*"
      }
    ]
  })
  
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${each.key}-s3-policy"
      Environment = each.key
      Type = "IAM Policy"
    }
  )
}

# Additional dynamic policies using policy_configurations variable
resource "aws_iam_policy" "custom_environment_policies" {
  for_each = var.policy_configurations
  
  name        = "${var.project_name}-${each.key}-custom-policy"
  description = "Custom policy for ${each.key} environment"
  
  # Dynamic policy generation using jsonencode() with complex conditions
  policy = jsonencode({
    Version = each.value.version
    Statement = [
      for statement in each.value.statements : {
        Sid        = lookup(statement, "sid", null)
        Effect     = statement.effect
        Action     = statement.actions
        Resource   = statement.resources
        Condition  = length(statement.conditions) > 0 ? statement.conditions : null
      }
    ]
  })
  
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${each.key}-custom-policy"
      Environment = each.key
      Type = "Custom IAM Policy"
    }
  )
}

# IAM Roles for each environment with dynamic assume role policy
resource "aws_iam_role" "environment_roles" {
  for_each = var.environments
  
  name = "${var.project_name}-${each.key}-role"
  path = "/${var.project_name}/"
  description = "IAM role for ${each.key} environment"
  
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
  
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${each.key}-role"
      Environment = each.key
      Type = "IAM Role"
    }
  )
}

# Attach environment-specific S3 policies to roles
resource "aws_iam_role_policy_attachment" "environment_s3_policy_attachment" {
  for_each = var.environments
  
  role       = aws_iam_role.environment_roles[each.key].name
  policy_arn = aws_iam_policy.environment_policies[each.key].arn
}

# Attach custom policies to roles
resource "aws_iam_role_policy_attachment" "environment_custom_policy_attachment" {
  for_each = var.policy_configurations
  
  role       = aws_iam_role.environment_roles[each.key].name
  policy_arn = aws_iam_policy.custom_environment_policies[each.key].arn
}

# Create instance profiles for EC2 instances to assume roles
resource "aws_iam_instance_profile" "environment_instance_profiles" {
  for_each = var.environments
  
  name = "${var.project_name}-${each.key}-instance-profile"
  role = aws_iam_role.environment_roles[each.key].name
  
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${each.key}-instance-profile"
      Environment = each.key
      Type = "Instance Profile"
    }
  )
}

# Dynamic policy for S3 bucket-level permissions (optional)
resource "aws_iam_policy" "bucket_level_policies" {
  for_each = {
    for env in var.environments :
    env => local.environment_buckets[env]
  }
  
  name        = "${var.project_name}-${each.key}-bucket-level-policy"
  description = "Fine-grained bucket-level permissions for ${each.key} environment"
  
  # Generate bucket-specific policies using jsonencode()
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      # Storage bucket permissions
      {
        Sid = "StorageBucketPermissions"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::${each.value[0]}",
          "arn:aws:s3:::${each.value[0]}/*"
        ]
      },
      # Backup bucket permissions (read-only for most users)
      {
        Sid = "BackupBucketPermissions"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::${each.value[1]}",
          "arn:aws:s3:::${each.value[1]}/*"
        ]
      },
      # Logs bucket permissions (write-only for application logs)
      {
        Sid = "LogsBucketPermissions"
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl"
        ]
        Resource = [
          "arn:aws:s3:::${each.value[2]}/*"
        ]
      }
    ]
  })
  
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${each.key}-bucket-level-policy"
      Environment = each.key
      Type = "Bucket-Level Policy"
    }
  )
}

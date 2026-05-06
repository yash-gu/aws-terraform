# IAM Users with Environment-Specific S3 Bucket Access

# Create IAM Users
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

# Create Environment-Specific S3 Policies
resource "aws_iam_policy" "s3_policies" {
  for_each = var.users
  
  name = "${var.project_name}-${each.key}-s3-policy"
  description = "S3 access policy for ${each.key} to ${each.value.bucket_suffix} bucket only"
  
  # Dynamic policy using jsonencode()
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      # Allow access to user's environment-specific bucket
      {
        Sid = "AllowAccessToOwnBucket"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket",
          "s3:GetBucketLocation"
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
  
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${each.key}-s3-policy"
      Environment = each.value.environment
      User = each.key
      Project = var.project_name
    }
  )
}

# Attach policies to users
resource "aws_iam_user_policy_attachment" "policy_attachments" {
  for_each = var.users
  
  user       = aws_iam_user.app_users[each.key].name
  policy_arn = aws_iam_policy.s3_policies[each.key].arn
}

# Create login profiles for console access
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

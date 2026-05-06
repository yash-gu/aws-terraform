# Create a map of bucket configurations for for_each
locals {
  bucket_map = {
    for env in var.environments :
    env => {
      for suffix in var.bucket_suffixes :
      "${env}-${suffix}" => {
        bucket_name = "${var.project_name}-${env}-${suffix}"
        environment  = env
        suffix       = suffix
        config       = var.bucket_config[env]
      }
    }
  }
  
  # Flatten the nested map to create a single-level map for for_each
  flattened_buckets = merge([
    for env, buckets in local.bucket_map : buckets
  ]...)
}

# S3 Buckets using for_each
resource "aws_s3_bucket" "app_buckets" {
  for_each = local.flattened_buckets
  
  bucket = each.value.bucket_name
  
  tags = merge(
    var.tags,
    {
      Name        = each.value.bucket_name
      Environment = each.value.environment
      Suffix      = each.value.suffix
      Versioning  = each.value.config.versioning_enabled ? "Enabled" : "Disabled"
    }
  )
}

# Conditional S3 Bucket Versioning - Only enabled when versioning = true
resource "aws_s3_bucket_versioning" "app_buckets" {
  for_each = {
    for k, bucket in aws_s3_bucket.app_buckets :
    k => bucket
    if local.flattened_buckets[k].config.versioning_enabled == true
  }
  
  bucket = each.value.id
  versioning_configuration {
    status = "Enabled"
  }
}

# S3 Bucket Encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "app_buckets" {
  for_each = aws_s3_bucket.app_buckets
  
  bucket = each.value.id
  
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = local.flattened_buckets[each.key].config.encryption_type
    }
  }
}

# S3 Bucket Public Access Block (Security Best Practice)
resource "aws_s3_bucket_public_access_block" "app_buckets" {
  for_each = aws_s3_bucket.app_buckets
  
  bucket = each.value.id
  
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# S3 Bucket Lifecycle Configuration
resource "aws_s3_bucket_lifecycle_configuration" "app_buckets" {
  for_each = aws_s3_bucket.app_buckets
  
  bucket = each.value.id
  
  dynamic "rule" {
    for_each = local.flattened_buckets[each.key].config.lifecycle_rules
    content {
      id     = rule.value.id
      status = rule.value.status
      
      filter {
        prefix = ""
      }
      
      # Add noncurrent version expiration only for buckets with versioning enabled
      dynamic "noncurrent_version_expiration" {
        for_each = local.flattened_buckets[each.key].config.versioning_enabled ? [1] : []
        content {
          noncurrent_days = rule.value.days + 15
        }
      }
      
      transition {
        days          = rule.value.days
        storage_class = "STANDARD_IA"
      }
      
      expiration {
        days = rule.value.days + 30
      }
    }
  }
}

# S3 Bucket Logging (Optional - logs to separate bucket)
resource "aws_s3_bucket_logging" "app_buckets" {
  for_each = {
    for k, v in aws_s3_bucket.app_buckets :
    k => v
    if contains(var.bucket_suffixes, "logs") && local.flattened_buckets[k].suffix != "logs"
  }
  
  bucket = each.value.id
  
  target_bucket = "${var.project_name}-${local.flattened_buckets[each.key].environment}-logs"
  target_prefix = "log/"
}

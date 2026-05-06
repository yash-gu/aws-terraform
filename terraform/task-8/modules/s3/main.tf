variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "bucket_suffix" {
  description = "Suffix for bucket name"
  type        = string
  default     = "storage"
}

variable "versioning_enabled" {
  description = "Enable S3 bucket versioning"
  type        = bool
  default     = true
}

variable "lifecycle_enabled" {
  description = "Enable S3 bucket lifecycle rules"
  type        = bool
  default     = true
}

variable "transition_days" {
  description = "Days to transition to Standard-IA"
  type        = number
  default     = 30
}

variable "expiration_days" {
  description = "Days to expire objects"
  type        = number
  default     = 90
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
  default     = {}
}

# S3 Bucket with Versioning
resource "aws_s3_bucket" "main" {
  bucket = "${var.project_name}-${var.environment}-${var.bucket_suffix}"
  
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-${var.bucket_suffix}"
      Project = var.project_name
      Environment = var.environment
      Type = var.bucket_suffix
      Versioning = var.versioning_enabled ? "Enabled" : "Disabled"
    }
  )
}

# S3 Bucket Versioning
resource "aws_s3_bucket_versioning" "main" {
  count  = var.versioning_enabled ? 1 : 0
  bucket = aws_s3_bucket.main.id
  versioning_configuration {
    status = "Enabled"
  }
}

# S3 Bucket Server-Side Encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "main" {
  bucket = aws_s3_bucket.main.id
  
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# S3 Bucket Public Access Block
resource "aws_s3_bucket_public_access_block" "main" {
  bucket = aws_s3_bucket.main.id
  
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# S3 Bucket Lifecycle Configuration
resource "aws_s3_bucket_lifecycle_configuration" "main" {
  count  = var.lifecycle_enabled ? 1 : 0
  bucket = aws_s3_bucket.main.id
  
  rule {
    id     = "${var.project_name}-${var.environment}-lifecycle"
    status = "Enabled"
    
    filter {
      prefix = ""
    }
    
    transition {
      days          = var.transition_days
      storage_class = "STANDARD_IA"
    }
    
    # Add noncurrent version expiration only if versioning is enabled
    dynamic "noncurrent_version_expiration" {
      for_each = var.versioning_enabled ? [1] : []
      content {
        noncurrent_days = var.expiration_days + 30
      }
    }
    
    expiration {
      days = var.expiration_days
    }
  }
}

# S3 Bucket Logging
resource "aws_s3_bucket_logging" "main" {
  count  = var.bucket_suffix != "logs" ? 1 : 0
  bucket = aws_s3_bucket.main.id
  
  target_bucket = "${var.project_name}-${var.environment}-logs"
  target_prefix = "log/"
}

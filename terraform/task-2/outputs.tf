output "s3_buckets" {
  description = "Map of S3 bucket information"
  value = {
    for k, bucket in aws_s3_bucket.app_buckets :
    k => {
      name        = bucket.bucket
      arn         = bucket.arn
      region      = bucket.region
      environment = bucket.tags["Environment"]
      suffix      = bucket.tags["Suffix"]
    }
  }
}

output "s3_bucket_names" {
  description = "List of all S3 bucket names"
  value       = values(aws_s3_bucket.app_buckets)[*].bucket
}

output "s3_bucket_arns" {
  description = "List of all S3 bucket ARNs"
  value       = values(aws_s3_bucket.app_buckets)[*].arn
}

output "dev_buckets" {
  description = "Development environment S3 buckets"
  value = {
    for k, bucket in aws_s3_bucket.app_buckets :
    k => bucket.bucket
    if bucket.tags["Environment"] == "dev"
  }
}

output "staging_buckets" {
  description = "Staging environment S3 buckets"
  value = {
    for k, bucket in aws_s3_bucket.app_buckets :
    k => bucket.bucket
    if bucket.tags["Environment"] == "staging"
  }
}

output "prod_buckets" {
  description = "Production environment S3 buckets"
  value = {
    for k, bucket in aws_s3_bucket.app_buckets :
    k => bucket.bucket
    if bucket.tags["Environment"] == "prod"
  }
}

output "storage_buckets" {
  description = "Storage type S3 buckets"
  value = {
    for k, bucket in aws_s3_bucket.app_buckets :
    k => bucket.bucket
    if bucket.tags["Suffix"] == "storage"
  }
}

output "backup_buckets" {
  description = "Backup type S3 buckets"
  value = {
    for k, bucket in aws_s3_bucket.app_buckets :
    k => bucket.bucket
    if bucket.tags["Suffix"] == "backups"
  }
}

output "log_buckets" {
  description = "Log type S3 buckets"
  value = {
    for k, bucket in aws_s3_bucket.app_buckets :
    k => bucket.bucket
    if bucket.tags["Suffix"] == "logs"
  }
}

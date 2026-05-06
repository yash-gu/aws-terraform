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
      versioning  = bucket.tags["Versioning"]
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

output "versioned_buckets" {
  description = "S3 buckets with versioning enabled"
  value = {
    for k, bucket in aws_s3_bucket.app_buckets :
    k => bucket.bucket
    if local.flattened_buckets[k].config.versioning_enabled == true
  }
}

output "non_versioned_buckets" {
  description = "S3 buckets without versioning"
  value = {
    for k, bucket in aws_s3_bucket.app_buckets :
    k => bucket.bucket
    if local.flattened_buckets[k].config.versioning_enabled == false
  }
}

output "dev_buckets" {
  description = "Development environment S3 buckets"
  value = {
    for k, bucket in aws_s3_bucket.app_buckets :
    k => {
      name       = bucket.bucket
      versioning = local.flattened_buckets[k].config.versioning_enabled
    }
    if bucket.tags["Environment"] == "dev"
  }
}

output "staging_buckets" {
  description = "Staging environment S3 buckets"
  value = {
    for k, bucket in aws_s3_bucket.app_buckets :
    k => {
      name       = bucket.bucket
      versioning = local.flattened_buckets[k].config.versioning_enabled
    }
    if bucket.tags["Environment"] == "staging"
  }
}

output "prod_buckets" {
  description = "Production environment S3 buckets"
  value = {
    for k, bucket in aws_s3_bucket.app_buckets :
    k => {
      name       = bucket.bucket
      versioning = local.flattened_buckets[k].config.versioning_enabled
    }
    if bucket.tags["Environment"] == "prod"
  }
}

output "versioning_configuration" {
  description = "Versioning configuration for all buckets"
  value = {
    for k, bucket in aws_s3_bucket.app_buckets :
    k => {
      bucket_name = bucket.bucket
      versioning_enabled = local.flattened_buckets[k].config.versioning_enabled
      has_versioning_resource = contains(keys(aws_s3_bucket_versioning.app_buckets), k)
    }
  }
}

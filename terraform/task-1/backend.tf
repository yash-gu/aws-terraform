terraform {
  backend "s3" {
    bucket         = "terraform-state-bucket-name"  # Replace with your S3 bucket name
    key            = "vpc/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"  # Optional: for state locking
  }
}

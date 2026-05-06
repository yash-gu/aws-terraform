terraform {
  backend "s3" {
    bucket         = "devops-assignment-tf-state"
    key            = "terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "devops-assignment-tf-locks"
  }
}
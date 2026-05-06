# Terraform VPC Infrastructure

This Terraform configuration creates a complete VPC infrastructure with the following components:

## Resources Created

- **VPC**: Main virtual private cloud with DNS support
- **Public Subnets**: 2 public subnets across 2 availability zones
- **Private Subnets**: 2 private subnets across 2 availability zones
- **Internet Gateway**: For public subnet internet access
- **NAT Gateway**: For private subnet outbound internet access
- **Route Tables**: Separate route tables for public and private subnets
- **Elastic IP**: Static IP for the NAT Gateway

## Prerequisites

1. AWS CLI configured with appropriate permissions
2. S3 bucket for Terraform state storage
3. (Optional) DynamoDB table for state locking

## Setup Instructions

1. **Update Backend Configuration**:
   Edit `backend.tf` and replace:
   - `terraform-state-bucket-name` with your actual S3 bucket name
   - `terraform-state-lock` with your DynamoDB table name (if using state locking)

2. **Initialize Terraform**:
   ```bash
   cd terraform
   terraform init
   ```

3. **Plan the Deployment**:
   ```bash
   terraform plan
   ```

4. **Apply the Configuration**:
   ```bash
   terraform apply
   ```

## Configuration

The infrastructure uses the following default configuration:
- **Region**: us-east-1
- **VPC CIDR**: 10.0.0.0/16
- **Public Subnets**: 10.0.1.0/24, 10.0.2.0/24
- **Private Subnets**: 10.0.10.0/24, 10.0.20.0/24
- **Availability Zones**: us-east-1a, us-east-1b

You can customize these values by modifying the `variables.tf` file or by using `-var` flags when running Terraform commands.

## Outputs

After deployment, you'll get outputs for:
- VPC ID and CIDR block
- Public and private subnet IDs
- Internet Gateway and NAT Gateway IDs
- Route table IDs
- Availability zones used

## Cleanup

To destroy all created resources:
```bash
terraform destroy
```

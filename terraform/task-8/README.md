# Terraform Multi-Environment Infrastructure

This Terraform configuration creates a complete multi-environment infrastructure using modules with conditional logic for different deployment patterns.

## Overview

The configuration supports multiple environments (dev, staging, prod) with different deployment patterns:

- **Dev**: Single EC2 instance (no auto scaling)
- **Staging**: Auto scaling group (2-4 instances)
- **Prod**: Auto scaling group (2-5 instances)

## Infrastructure Components

### VPC Module (`modules/vpc`)
- ✅ 2 public subnets + 2 private subnets (multi-AZ)
- ✅ Internet Gateway + NAT Gateway
- ✅ Route tables and associations

### EC2 Module (`modules/ec2`)
- ✅ Launch Template with Nginx installation
- ✅ Auto Scaling Group (conditional)
- ✅ Single EC2 instance (dev only)
- ✅ Security Groups (ALB → EC2 only)

### ALB Module (`modules/alb`)
- ✅ Application Load Balancer (public)
- ✅ HTTP traffic routing to backend
- ✅ Security Groups (HTTP → ALB)

### RDS Module (`modules/rds`)
- ✅ MySQL/PostgreSQL database
- ✅ Private subnet deployment
- ✅ Accessible only from EC2
- ✅ Lifecycle rules to prevent DB deletion

### S3 Module (`modules/s3`)
- ✅ Multiple buckets (storage, backups, logs)
- ✅ Versioning enabled
- ✅ Lifecycle rules

## Directory Structure

```
terraform-multi-env/
├── main.tf              # Main configuration with module calls
├── variables.tf          # Global variables
├── outputs.tf           # Resource outputs
├── provider.tf          # AWS provider configuration
├── dev.tfvars          # Dev environment variables
├── staging.tfvars       # Staging environment variables
├── prod.tfvars          # Prod environment variables
└── modules/
    ├── vpc/
    │   ├── main.tf
    │   └── outputs.tf
    ├── ec2/
    │   ├── main.tf
    │   └── outputs.tf
    ├── rds/
    │   ├── main.tf
    │   └── outputs.tf
    ├── s3/
    │   ├── main.tf
    │   └── outputs.tf
    └── alb/
        ├── main.tf
        └── outputs.tf
```

## Key Features

### Conditional Logic
```hcl
# Dev: Single instance
enable_autoscaling = false

# Prod: Auto scaling
enable_autoscaling = true
min_size = 2
max_size = 5
desired_capacity = 3
```

### Environment-Specific Configuration
Each environment has its own `.tfvars` file with specific settings:

- **Dev**: Smaller instances, no deletion protection
- **Staging**: Medium instances, deletion protection enabled
- **Prod**: Larger instances, deletion protection enabled, HTTPS listener

### Module-Based Architecture
- **Reusable**: Each component is a separate module
- **Configurable**: Variables passed to modules for customization
- **Maintainable**: Clear separation of concerns

### Security Configuration
- **ALB Security Group**: HTTP/HTTPS from internet
- **EC2 Security Group**: HTTP from ALB, SSH from anywhere, DB access
- **RDS Security Group**: Database access from EC2 only

### Database Protection
```hcl
# Lifecycle rule prevents DB deletion
deletion_protection = true  # Enabled for prod/staging, disabled for dev
```

## Usage

### Prerequisites

1. AWS CLI configured with appropriate permissions
2. Terraform installed
3. SSH key pairs created in AWS

### Deployment

1. **Select Environment**:
   ```bash
   cd terraform-multi-env
   terraform init
   ```

2. **Deploy Dev Environment**:
   ```bash
   terraform apply -var-file="dev.tfvars"
   ```

3. **Deploy Staging Environment**:
   ```bash
   terraform apply -var-file="staging.tfvars"
   ```

4. **Deploy Production Environment**:
   ```bash
   terraform apply -var-file="prod.tfvars"
   ```

### Customization

#### Modify Instance Types
Edit environment-specific `.tfvars` files:
```hcl
# dev.tfvars
instance_type = "t3.micro"

# prod.tfvars  
instance_type = "t3.medium"
```

#### Change Database Engine
```hcl
# staging.tfvars
engine = "postgres"

# prod.tfvars
engine = "mysql"
```

#### Adjust Auto Scaling
```hcl
# staging.tfvars
min_size = 2
max_size = 4
desired_capacity = 2

# prod.tfvars
min_size = 3
max_size = 8
desired_capacity = 4
```

## Environment Configurations

### Development Environment
- **VPC CIDR**: 10.0.0.0/16
- **Instance**: t3.micro (single instance)
- **Database**: db.t3.micro, 20GB storage
- **Auto Scaling**: Disabled
- **DB Protection**: Disabled (allows easy recreation)

### Staging Environment
- **VPC CIDR**: 10.1.0.0/16
- **Instance**: t3.small (auto scaling 2-4)
- **Database**: db.t3.small, 100GB storage
- **Auto Scaling**: Enabled
- **DB Protection**: Enabled

### Production Environment
- **VPC CIDR**: 10.2.0.0/16
- **Instance**: t3.medium (auto scaling 2-5)
- **Database**: db.t3.medium, 100GB storage
- **Auto Scaling**: Enabled
- **DB Protection**: Enabled
- **HTTPS**: Enabled on ALB

## Security Best Practices

- ✅ **Network Isolation**: Separate VPCs per environment
- ✅ **Least Privilege**: Minimal required permissions
- ✅ **Data Protection**: DB deletion protection in production
- ✅ **Encryption**: S3 versioning, RDS encryption
- ✅ **Access Control**: Security groups restrict traffic flow

## Outputs

After deployment, you'll get outputs for:
- VPC information (ID, subnets, gateways)
- Load balancer details (DNS, ARN)
- EC2 instances and auto scaling groups
- RDS database endpoint and configuration
- S3 bucket names and ARNs

## Advanced Features

### Dynamic Resource Creation
```hcl
# Conditional auto scaling based on environment
enable_autoscaling = lookup(local.env_vars, "enable_autoscaling", var.environment == "prod")
```

### Module Composition
```hcl
# Multiple S3 buckets for different purposes
module "s3_storage" { ... }  # Application data
module "s3_backups" { ... }  # Database backups
module "s3_logs"    { ... }  # Application logs
```

### User Data Scripts
```bash
#!/bin/bash
yum update -y
yum install -y nginx
systemctl start nginx
systemctl enable nginx
echo "<h1>Hello from ${var.environment} environment!</h1>" > /usr/share/nginx/html/index.html
```

## Important Notes

- **Environment Isolation**: Each environment uses separate CIDR blocks
- **Resource Naming**: Consistent naming with environment prefixes
- **Cost Optimization**: Different instance sizes per environment
- **Data Safety**: Lifecycle rules prevent accidental deletion
- **Scalability**: Auto scaling only in non-dev environments

## Cleanup

To destroy a specific environment:
```bash
terraform destroy -var-file="dev.tfvars"  # Destroy dev only
```

To destroy all environments:
```bash
terraform destroy  # Destroy all (use with caution)
```

## Dependencies

- **AWS Provider**: ~> 5.0
- **Terraform**: Compatible with latest version
- **Modules**: Self-contained, no external dependencies

This infrastructure provides a complete, production-ready setup with proper separation of environments, security best practices, and scalable architecture.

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

variable "engine" {
  description = "Database engine"
  type        = string
  default     = "mysql"
  
  validation {
    condition = contains(["mysql", "postgres"], var.engine)
    error_message = "Engine must be either mysql or postgres."
  }
}

variable "engine_version" {
  description = "Database engine version"
  type        = string
  default     = "8.0"
}

variable "instance_class" {
  description = "Database instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Allocated storage in GB"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "myapp"
}

variable "username" {
  description = "Database username"
  type        = string
  default     = "admin"
}

variable "password" {
  description = "Database password"
  type        = string
  sensitive   = true
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs"
  type        = list(string)
}

variable "ec2_security_group_id" {
  description = "EC2 security group ID for database access"
  type        = string
}

variable "backup_retention_period" {
  description = "Backup retention period in days"
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
  default     = {}
}

# Database Subnet Group
resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-${var.environment}-db-subnet-group"
  subnet_ids = var.private_subnet_ids
  
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-db-subnet-group"
      Project = var.project_name
      Environment = var.environment
    }
  )
}

# Database Security Group
resource "aws_security_group" "rds" {
  name_prefix = "${var.project_name}-${var.environment}-rds-sg"
  vpc_id      = var.vpc_id
  
  # Allow access from EC2 instances
  ingress {
    description     = "MySQL/PostgreSQL access from EC2"
    from_port       = var.engine == "mysql" ? 3306 : 5432
    to_port         = var.engine == "mysql" ? 3306 : 5432
    protocol        = "tcp"
    security_groups = [var.ec2_security_group_id]
  }
  
  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-rds-sg"
      Project = var.project_name
      Environment = var.environment
    }
  )
}

# Database Parameter Group
resource "aws_db_parameter_group" "main" {
  family = var.engine == "mysql" ? "mysql8.0" : "postgresql14"
  
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-db-params"
      Project = var.project_name
      Environment = var.environment
    }
  )
}

# Database Option Group (MySQL specific)
resource "aws_db_option_group" "main" {
  count                = var.engine == "mysql" ? 1 : 0
  name                 = "${var.project_name}-${var.environment}-db-options"
  option_group_description = "Option group for ${var.project_name} ${var.environment} MySQL database"
  engine_name          = "mysql"
  major_engine_version  = "8.0"
  
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-db-options"
      Project = var.project_name
      Environment = var.environment
    }
  )
}

# RDS Instance with Lifecycle Rule to Prevent Deletion
resource "aws_db_instance" "main" {
  identifier = "${var.project_name}-${var.environment}-db"
  
  engine         = var.engine
  engine_version = var.engine_version
  instance_class = var.instance_class
  
  allocated_storage     = var.allocated_storage
  max_allocated_storage = 100
  storage_type         = "gp2"
  storage_encrypted    = true
  
  db_name  = var.db_name
  username = var.username
  password = var.password
  
  port = var.engine == "mysql" ? 3306 : 5432
  
  vpc_security_group_ids = [aws_security_group.rds.id]
  db_subnet_group_name   = aws_db_subnet_group.main.name
  parameter_group_name  = aws_db_parameter_group.main.name
  
  # Option group only for MySQL
  option_group_name = var.engine == "mysql" ? aws_db_option_group.main[0].name : null
  
  backup_retention_period = var.backup_retention_period
  backup_window          = "03:00-04:00"
  maintenance_window     = "sun:04:00-sun:05:00"
  
  skip_final_snapshot       = false
  final_snapshot_identifier = var.deletion_protection ? null : "${var.project_name}-${var.environment}-db-final-snapshot"
  
  deletion_protection = var.deletion_protection
  
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-db"
      Project = var.project_name
      Environment = var.environment
      Engine = var.engine
    }
  )
}

# Lifecycle Rule to Prevent DB Deletion
resource "aws_iam_policy" "db_protection_policy" {
  count = var.deletion_protection ? 1 : 0
  
  name        = "${var.project_name}-${var.environment}-db-protection"
  description = "Policy to prevent RDS instance deletion"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Deny"
        Action = [
          "rds:DeleteDBInstance",
          "rds:DeleteDBSnapshot",
          "rds:DeleteDBCluster",
          "rds:DeleteDBClusterSnapshot"
        ]
        Resource = [
          aws_db_instance.main.arn
        ]
        Condition = {
          StringNotEquals = {
            "aws:RequestedRegion" = [var.region]
          }
        }
      }
    ]
  })
  
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-db-protection"
      Project = var.project_name
      Environment = var.environment
    }
  )
}

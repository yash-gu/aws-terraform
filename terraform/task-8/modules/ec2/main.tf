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

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "SSH key pair name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs"
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "ALB security group ID"
  type        = string
}

variable "db_security_group_id" {
  description = "Database security group ID"
  type        = string
}

variable "min_size" {
  description = "Minimum number of instances"
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum number of instances"
  type        = number
  default     = 5
}

variable "desired_capacity" {
  description = "Desired number of instances"
  type        = number
  default     = 2
}

variable "enable_autoscaling" {
  description = "Enable auto scaling (false for dev, true for prod)"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
  default     = {}
}

# EC2 Security Group
resource "aws_security_group" "ec2" {
  name_prefix = "${var.project_name}-${var.environment}-ec2-sg"
  vpc_id      = var.vpc_id
  
  # Allow HTTP from ALB
  ingress {
    description = "HTTP from ALB"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    security_groups = [var.alb_security_group_id]
  }
  
  # Allow HTTPS from ALB
  ingress {
    description = "HTTPS from ALB"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    security_groups = [var.alb_security_group_id]
  }
  
  # Allow SSH from anywhere (for management)
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  # Allow access to database
  egress {
    description = "Access to database"
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    security_groups = [var.db_security_group_id]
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
      Name = "${var.project_name}-${var.environment}-ec2-sg"
      Project = var.project_name
      Environment = var.environment
    }
  )
}

# Launch Template
resource "aws_launch_template" "web" {
  name_prefix   = "${var.project_name}-${var.environment}-web"
  image_id      = "ami-0c02fb55956c7d316" # Amazon Linux 2
  instance_type = var.instance_type
  key_name      = var.key_name
  
  vpc_security_group_ids = [aws_security_group.ec2.id]
  
  user_data = base64encode(<<-EOF
              #!/bin/bash
              yum update -y
              yum install -y nginx
              systemctl start nginx
              systemctl enable nginx
              echo "<h1>Hello from ${var.environment} environment!</h1>" > /usr/share/nginx/html/index.html
              EOF
  )
  
  tag_specifications {
    resource_type = "instance"
    tags = merge(
      var.tags,
      {
        Name = "${var.project_name}-${var.environment}-web"
        Project = var.project_name
        Environment = var.environment
        Type = "web"
      }
    )
  }
}

# Auto Scaling Group (only for prod/staging)
resource "aws_autoscaling_group" "web" {
  count                = var.enable_autoscaling ? 1 : 0
  name                 = "${var.project_name}-${var.environment}-web-asg"
  vpc_zone_identifier  = var.private_subnet_ids
  desired_capacity     = var.desired_capacity
  max_size            = var.max_size
  min_size            = var.min_size
  
  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }
  
  health_check_type         = "EC2"
  health_check_grace_period = 300
  
  tag {
    key                 = "Name"
    value               = "${var.project_name}-${var.environment}-web"
    propagate_at_launch = true
  }
  
  tag {
    key                 = "Project"
    value               = var.project_name
    propagate_at_launch = true
  }
  
  tag {
    key                 = "Environment"
    value               = var.environment
    propagate_at_launch = true
  }
}

# Single EC2 Instance (only for dev)
resource "aws_instance" "web" {
  count                = var.enable_autoscaling ? 0 : 1
  ami                  = "ami-0c02fb55956c7d316" # Amazon Linux 2
  instance_type        = var.instance_type
  key_name             = var.key_name
  subnet_id            = var.private_subnet_ids[0]
  vpc_security_group_ids = [aws_security_group.ec2.id]
  
  user_data = base64encode(<<-EOF
              #!/bin/bash
              yum update -y
              yum install -y nginx
              systemctl start nginx
              systemctl enable nginx
              echo "<h1>Hello from ${var.environment} environment!</h1>" > /usr/share/nginx/html/index.html
              EOF
  )
  
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-web"
      Project = var.project_name
      Environment = var.environment
      Type = "web"
    }
  )
}

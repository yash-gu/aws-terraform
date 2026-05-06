variable "vpc_id" {
  description = "VPC ID for the EC2 module"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs where EC2 instances will launch"
  type        = list(string)
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "ami_id" {
  description = "AMI ID to use for EC2 instances"
  type        = string
}

variable "desired_capacity" {
  description = "Number of EC2 instances to launch"
  type        = number
  default     = 2
}

variable "alb_security_group_id" {
  description = "Security group ID for the ALB to allow inbound traffic from"
  type        = string
}



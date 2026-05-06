region               = "us-east-1"
instance_type        = "t3.micro"
ami_id               = "ami-0c02fb55956c7d316"
vpc_cidr             = "10.0.0.0/16"
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.3.0/24"]
private_subnet_cidrs = ["10.0.2.0/24", "10.0.4.0/24"]
availability_zones   = ["us-east-1a", "us-east-1b"]
desired_capacity     = 2


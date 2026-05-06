resource "aws_security_group" "main" {
  name        = "ec2-sg"
  description = "Allow HTTP from ALB and all outbound traffic"
  vpc_id      = var.vpc_id
  tags = {
    Name = "ec2-security-group"
  }
}


resource "aws_security_group_rule" "main_egress" {
  type              = "egress"
  security_group_id = aws_security_group.main.id
  description       = "Allow all outbound traffic"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
}

resource "aws_security_group_rule" "alb_ingress" {
  type              = "ingress"
  security_group_id = aws_security_group.main.id
  description       = "Allow HTTP from ALB"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  source_security_group_id = var.alb_security_group_id
}

resource "aws_launch_template" "web" {
  name_prefix   = "web-"
  image_id      = var.ami_id
  instance_type = var.instance_type
  user_data     = <<EOF
#!/bin/bash
yum update -y
yum install -y httpd
systemctl start httpd
systemctl enable httpd
echo "Hello World" > /var/www/html/index.html
EOF
  
  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.main.id]
  }

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "web-instance"
    }
  }
}

resource "aws_autoscaling_group" "web" {
  name                = "web-asg"
  vpc_zone_identifier = var.private_subnet_ids
  desired_capacity    = var.desired_capacity
  max_size            = var.desired_capacity + 2
  min_size            = var.desired_capacity - 1
  
  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "web-instance"
    propagate_at_launch = true
  }
}

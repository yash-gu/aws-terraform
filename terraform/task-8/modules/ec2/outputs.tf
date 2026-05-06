output "ec2_security_group_id" {
  description = "ID of the EC2 security group"
  value       = aws_security_group.ec2.id
}

output "launch_template_id" {
  description = "ID of the launch template"
  value       = aws_launch_template.web.id
}

output "launch_template_name" {
  description = "Name of the launch template"
  value       = aws_launch_template.web.name
}

output "autoscaling_group_id" {
  description = "ID of the auto scaling group"
  value       = var.enable_autoscaling ? aws_autoscaling_group.web[0].id : null
}

output "autoscaling_group_name" {
  description = "Name of the auto scaling group"
  value       = var.enable_autoscaling ? aws_autoscaling_group.web[0].name : null
}

output "ec2_instance_id" {
  description = "ID of the EC2 instance (dev only)"
  value       = var.enable_autoscaling ? null : aws_instance.web[0].id
}

output "ec2_instance_private_ip" {
  description = "Private IP of the EC2 instance (dev only)"
  value       = var.enable_autoscaling ? null : aws_instance.web[0].private_ip
}

output "instance_type" {
  description = "Instance type used"
  value       = var.instance_type
}

output "enable_autoscaling" {
  description = "Whether auto scaling is enabled"
  value       = var.enable_autoscaling
}

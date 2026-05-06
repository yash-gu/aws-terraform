output "alb_security_group_id" {
  description = "Security group ID for the ALB"
  value       = aws_security_group.alb.id
}


output "alb_dns_name" {
  description = "DNS name of the ALB"
  value       = aws_lb.test.dns_name
}

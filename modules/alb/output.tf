output "alb_name" {
  value = aws_lb.application_lb.name
}

output "dns_zone_id" {
  value = aws_lb.application_lb.zone_id
}

output "aws_lb_target_group_arn" {
  value = aws_lb_target_group.lb_target_group.arn
}

output "alb_dns_name" {
  value = aws_lb.application_lb.dns_name
}

output "alb_dns_zoneid" {
  value = aws_lb.application_lb.zone_id
}



output "alb_sg_id" {
  value = aws_security_group.lb_sg.id
}

output "asg_sg_id" {
  value = aws_security_group.app_sg.id
}

output "mysql_sg_id" {
  value = aws_security_group.mysql_sg.id
}
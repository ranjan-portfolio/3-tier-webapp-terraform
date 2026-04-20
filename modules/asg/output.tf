output "asg_name" {
  value=aws_autoscaling_group.asg.name
}

output "asg_template_id" {
  value=aws_autoscaling_group.asg.launch_template[0].id
}
variable "aws_lb_target_group_arn" {
  description = "ALB target group , this will flow from alb module"
  type        = string

}

variable "vpc" {
  description = "This is altium vpc"
  type        = string
}

variable "asg_subnets" {
  description = "Subnets for ASG"
  type        = list(string)
}


variable "asg_security_group"{
  description = "ASG security group"
  type = string
}
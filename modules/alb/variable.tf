variable "altium_vpc" {
  type = string
}

variable "altium_public_subnet" {
  type = list(string)
}

variable "alb_certificate_arn" {
  description = "certificate arn"
  type        = string
}

variable "alb_sg" {
  type        = string
  description = "ALB ASG"
}
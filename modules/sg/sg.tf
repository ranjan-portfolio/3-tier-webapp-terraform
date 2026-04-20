resource "aws_security_group" "lb_sg" {
  name        = "lb-sg"
  vpc_id      = var.altium_vpc
  description = "This is a security group for load balancer"
  tags = {
    Name = "cde-lb-sg"
    env  = "poc"
  }
}

resource "aws_security_group" "app_sg" {
  name        = "app-sg"
  description = "app security group"
  vpc_id      = var.altium_vpc

  tags = {
    Name = "cde-app-sg"
    env  = "poc"
  }
}

resource "aws_security_group" "mysql_sg" {
  name        = "mysql-sg"
  description = "mysql sg"
  vpc_id      = var.altium_vpc

  tags = {
    Name = "cde-mysql-sg"
    env  = "poc"
  }
}
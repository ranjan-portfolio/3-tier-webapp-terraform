resource "aws_lb" "application_lb" {
  name               = "altium-lb"
  load_balancer_type = "application"
  internal           = false
  ip_address_type    = "ipv4"
  subnets            = toset(var.altium_public_subnet)
  security_groups    = [var.alb_sg]

  tags = {
    Name = "cde-alb"
    env  = "poc"
  }

}



resource "aws_lb_target_group" "lb_target_group" {
  name     = "app-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.altium_vpc
  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = {
    Name = "cde-lb-target-group"
    env  = "poc"
  }

}

resource "aws_lb_listener" "alb_listener" {
  protocol          = "HTTPS"
  port              = 443
  load_balancer_arn = aws_lb.application_lb.arn
  certificate_arn   = var.alb_certificate_arn
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.lb_target_group.arn
  }

  tags = {
    Name = "cde-alb_listener"
    env  = "poc"
  }

}

resource "aws_lb_listener" "http_redirect" {
  load_balancer_arn = aws_lb.application_lb.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type = "redirect"
    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }

  tags = {
    Name = "cde-alb_listener"
    env  = "poc"
  }
}


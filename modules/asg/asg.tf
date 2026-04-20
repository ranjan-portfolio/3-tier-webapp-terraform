
resource "aws_launch_template" "template" {
  name                   = "asg_test_altium"
  image_id               = data.aws_ami.amazon_linux_2023.image_id
  instance_type          = "t2.micro"
  vpc_security_group_ids = [var.asg_security_group]

  user_data = base64encode( <<-EOF
   #!/bin/bash
set -e
curl --fail -O https://example.com/package/install.sh
bash install.sh
sudo systemctl enable myapp
sudo systemctl start myapp
EOF
)

  tags = {
    Name = "cde-ec2"
    env = "poc"
  }
}

resource "aws_autoscaling_group" "asg" {

  min_size            = 1
  max_size            = 1
  vpc_zone_identifier = var.asg_subnets
  target_group_arns   = [var.aws_lb_target_group_arn]
  launch_template {
    id      = aws_launch_template.template.id
    version = "$Default"
  }
}


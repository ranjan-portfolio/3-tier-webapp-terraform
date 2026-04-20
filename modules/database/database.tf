resource "aws_instance" "mysql_ec2" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = "t3.micro"
  subnet_id              = var.mysql_subnet
  vpc_security_group_ids = [var.db_security_group]
  user_data              = <<-EOF
 #!/bin/bash
    set -e

    sudo dnf install -y mysql-community-server
    sudo systemctl enable --now mysqld

EOF
  tags                   = { Name = "cde-mysql-ec2" }
}


//This is assumed that MySQL binary and GPG key is already present and installed




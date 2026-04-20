resource "aws_vpc" "altium_vpc" {
  cidr_block           = var.altium_vpc_cidr_block
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "cde-vpc"
    env  = "poc"
  }
}



resource "aws_internet_gateway" "altium_igw" {
  vpc_id = aws_vpc.altium_vpc.id
  tags = {
    Name = "cde-igw"
    env  = "poc"
  }
}

resource "aws_eip" "eip" {
  count  = length(data.aws_availability_zones.availability_zone_data.names)
  domain = "vpc"
  tags = {
    Name = "cde-eip-${data.aws_availability_zones.availability_zone_data.names[count.index]}"
    env  = "poc"
  }
}

resource "aws_nat_gateway" "altium_nat_gateway" {
  count         = length(data.aws_availability_zones.availability_zone_data.names)
  allocation_id = aws_eip.eip[count.index].id
  subnet_id     = aws_subnet.alb_subnet[count.index].id

  depends_on = [aws_internet_gateway.altium_igw]

  tags = {
    Name = "cde-nat-gateway"
    env  = "poc"
  }
}



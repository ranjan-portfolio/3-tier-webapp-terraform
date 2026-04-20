// public routing 
resource "aws_route_table" "public_routing" {

  vpc_id = aws_vpc.altium_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.altium_igw.id
  }
  tags = {
    Name = "cde-public-routing"
    env  = "poc"
  }
}


resource "aws_route_table_association" "public_subnet_route_tb_association" {
  count          = length(data.aws_availability_zones.availability_zone_data.names)
  subnet_id      = aws_subnet.alb_subnet[count.index].id
  route_table_id = aws_route_table.public_routing.id

}

// private ec2 routing

resource "aws_route_table" "private_ec2_routing" {
  count  = length(data.aws_availability_zones.availability_zone_data.names)
  vpc_id = aws_vpc.altium_vpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.altium_nat_gateway[count.index].id
  }

  tags = {
    Name = "cde-private-ec2--routing"
    env  = "poc"
  }
}

resource "aws_route_table_association" "private_app_subnet_route_association" {
  count          = length(data.aws_availability_zones.availability_zone_data.names)
  subnet_id      = aws_subnet.ec2_private_subnet[count.index].id
  route_table_id = aws_route_table.private_ec2_routing[count.index].id

}

//private db routing

resource "aws_route_table" "private_db_routing" {
  count  = length(data.aws_availability_zones.availability_zone_data.names)
  vpc_id = aws_vpc.altium_vpc.id
  
  tags = {
    Name = "cde-private-db-routing"
    env  = "poc"
  }
}

resource "aws_route_table_association" "private_db_subnet_route_association" {
  count          = length(data.aws_availability_zones.availability_zone_data.names)
  subnet_id      = aws_subnet.mysql_db_private_subnet[count.index].id
  route_table_id = aws_route_table.private_db_routing[count.index].id
}



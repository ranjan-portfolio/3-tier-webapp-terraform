resource "aws_subnet" "alb_subnet" {
  count             = length(data.aws_availability_zones.availability_zone_data.names)
  vpc_id            = aws_vpc.altium_vpc.id
  availability_zone = data.aws_availability_zones.availability_zone_data.names[count.index]
  cidr_block        = cidrsubnet(aws_vpc.altium_vpc.cidr_block, 8, count.index + 1)
  tags = {
    Name = "public-subnet"
    env  = "poc"
  }
}



resource "aws_subnet" "ec2_private_subnet" {
  count                   = length(data.aws_availability_zones.availability_zone_data.names)
  vpc_id                  = aws_vpc.altium_vpc.id
  availability_zone       = data.aws_availability_zones.availability_zone_data.names[count.index]
  cidr_block              = cidrsubnet(aws_vpc.altium_vpc.cidr_block, 8, count.index + 101)
  map_public_ip_on_launch = false
  tags = {
    Name = "cde-app-subnet"
    env  = "poc"
  }
}

resource "aws_subnet" "mysql_db_private_subnet" {
  count                   = length(data.aws_availability_zones.availability_zone_data.names)
  vpc_id                  = aws_vpc.altium_vpc.id
  availability_zone       = data.aws_availability_zones.availability_zone_data.names[count.index]
  cidr_block              = cidrsubnet(aws_vpc.altium_vpc.cidr_block, 8, count.index + 201)
  map_public_ip_on_launch = false
  tags = {
    Name = "cde-db-subnet"
    env  = "poc"
  }
}
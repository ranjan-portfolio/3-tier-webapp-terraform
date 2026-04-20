output "aws_ec2_subnet" {
  value = aws_subnet.ec2_private_subnet[*].id
}

output "aws_db_subnet" {
  value = aws_subnet.mysql_db_private_subnet[*].id

}

output "aws_alb_subnet" {
  value = aws_subnet.alb_subnet[*].id
}

output "aws_vpc" {
  value = aws_vpc.altium_vpc.id
}
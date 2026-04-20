locals {
  alb_subnet_cidrs = [for i in range(3) : cidrsubnet(var.altium_vpc_cidr_block, 8, i + 1)]
}


resource "aws_network_acl" "app_nacl" {
  vpc_id     = aws_vpc.altium_vpc.id
  subnet_ids = aws_subnet.ec2_private_subnet[*].id
  tags       = { Name = "cde-app-nacl", env = "poc" }
}

# Inbound: Allow port 80 from each ALB subnet individually
resource "aws_network_acl_rule" "app_inbound_alb" {
  count          = length(local.alb_subnet_cidrs)
  network_acl_id = aws_network_acl.app_nacl.id
  rule_number    = 100 + count.index * 10
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = local.alb_subnet_cidrs[count.index]
  from_port      = 443
  to_port        = 443
}

# Inbound: Allow ephemeral return traffic (responses from example.com / secureweb.com)
resource "aws_network_acl_rule" "app_inbound_ephemeral" {
  network_acl_id = aws_network_acl.app_nacl.id
  rule_number    = 200
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 1024
  to_port        = 65535
}

# Inbound: Deny everything else
resource "aws_network_acl_rule" "app_inbound_deny_all" {
  network_acl_id = aws_network_acl.app_nacl.id
  rule_number    = 32766
  egress         = false
  protocol       = "-1"
  rule_action    = "deny"
  cidr_block     = "0.0.0.0/0"
  from_port      = 0
  to_port        = 0
}

# Outbound: Allow HTTPS to internet (NAT GW forwards to example.com / secureweb.com)
resource "aws_network_acl_rule" "app_outbound_https" {
  network_acl_id = aws_network_acl.app_nacl.id
  rule_number    = 100
  egress         = true
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 443
  to_port        = 443
}

# Outbound: Allow ephemeral ports back to ALB subnets (responses to ALB health checks / requests)
resource "aws_network_acl_rule" "app_outbound_ephemeral" {
  count          = length(local.alb_subnet_cidrs)
  network_acl_id = aws_network_acl.app_nacl.id
  rule_number    = 200 + count.index * 10
  egress         = true
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = local.alb_subnet_cidrs[count.index]
  from_port      = 1024
  to_port        = 65535
}

# Outbound: Deny everything else
resource "aws_network_acl_rule" "app_outbound_deny_all" {
  network_acl_id = aws_network_acl.app_nacl.id
  rule_number    = 32766
  egress         = true
  protocol       = "-1"
  rule_action    = "deny"
  cidr_block     = "0.0.0.0/0"
  from_port      = 0
  to_port        = 0
}



resource "aws_network_acl" "db_nacl" {
  vpc_id     = aws_vpc.altium_vpc.id
  subnet_ids = aws_subnet.mysql_db_private_subnet[*].id
  tags       = { Name = "cde-db-nacl", env = "poc" }
}

# Inbound: Allow MySQL from each App subnet individually
resource "aws_network_acl_rule" "db_inbound_mysql" {
  count          = length(aws_subnet.ec2_private_subnet)
  network_acl_id = aws_network_acl.db_nacl.id
  rule_number    = 100 + count.index * 10
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = aws_subnet.ec2_private_subnet[count.index].cidr_block
  from_port      = 3306
  to_port        = 3306
}

# Inbound: Deny everything else
resource "aws_network_acl_rule" "db_inbound_deny_all" {
  network_acl_id = aws_network_acl.db_nacl.id
  rule_number    = 32766
  egress         = false
  protocol       = "-1"
  rule_action    = "deny"
  cidr_block     = "0.0.0.0/0"
  from_port      = 0
  to_port        = 0
}

# Outbound: Allow ephemeral responses back to App subnets only
resource "aws_network_acl_rule" "db_outbound_ephemeral" {
  count          = length(aws_subnet.ec2_private_subnet)
  network_acl_id = aws_network_acl.db_nacl.id
  rule_number    = 100 + count.index * 10
  egress         = true
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = aws_subnet.ec2_private_subnet[count.index].cidr_block
  from_port      = 1024
  to_port        = 65535
}

# Outbound: Deny everything else — no internet for DB tier
resource "aws_network_acl_rule" "db_outbound_deny_all" {
  network_acl_id = aws_network_acl.db_nacl.id
  rule_number    = 32766
  egress         = true
  protocol       = "-1"
  rule_action    = "deny"
  cidr_block     = "0.0.0.0/0"
  from_port      = 0
  to_port        = 0
}
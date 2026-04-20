
module "vpc" {
  source = "../../modules/vpc"
}

module "acm" {
  source      = "../../modules/acm"
  domain_name = var.domain
  zone_id     = var.zone_id
}

module "security_groups" {
  source     = "../../modules/sg"
  altium_vpc = module.vpc.aws_vpc
}



module "alb" {
  source               = "../../modules/alb"
  alb_certificate_arn  = module.acm.cert_validation_arn
  altium_public_subnet = module.vpc.aws_alb_subnet
  altium_vpc           = module.vpc.aws_vpc
  alb_sg               = module.security_groups.alb_sg_id

}

module "asg" {
  source                  = "../../modules/asg"
  aws_lb_target_group_arn = module.alb.aws_lb_target_group_arn
  asg_security_group      = module.security_groups.asg_sg_id
  asg_subnets             = module.vpc.aws_ec2_subnet
  vpc                     = module.vpc.aws_vpc
}


module "database" {
  source            = "../../modules/database"
  mysql_subnet      = module.vpc.aws_db_subnet[0]
  db_security_group = module.security_groups.mysql_sg_id
  altium_vpc        = module.vpc.aws_vpc
}


resource "aws_security_group_rule" "alb_inbound_https" {
  type              = "ingress"
  security_group_id = module.security_groups.alb_sg_id
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = var.allowed_inbound_cidrs
  description       = "HTTPS from allowed IPs"
}

resource "aws_security_group_rule" "alb_egress_to_app" {
  type                     = "egress"
  security_group_id        = module.security_groups.alb_sg_id
  from_port                = 80
  to_port                  = 80
  protocol                 = "tcp"
  source_security_group_id = module.security_groups.asg_sg_id
  description              = "ALB to App EC2 only"
}

resource "aws_security_group_rule" "app_inbound_from_alb" {
  type                     = "ingress"
  security_group_id        = module.security_groups.asg_sg_id
  from_port                = 80
  to_port                  = 80
  protocol                 = "tcp"
  source_security_group_id = module.security_groups.alb_sg_id
  description              = "HTTP from ALB only"
}

resource "aws_security_group_rule" "app_egress_to_mysql" {
  type                     = "egress"
  security_group_id        = module.security_groups.asg_sg_id
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  source_security_group_id = module.security_groups.mysql_sg_id
  description              = "App to MySQL"
}

resource "aws_security_group_rule" "app_egress_example_com" {
  type              = "egress"
  security_group_id = module.security_groups.asg_sg_id
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = ["172.66.147.243/32", "104.20.23.154/32"] //as taken from dig command
  description       = "Package install from example.com"
}

resource "aws_security_group_rule" "app_egress_secureweb" {
  type              = "egress"
  security_group_id = module.security_groups.asg_sg_id
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = ["63.176.8.218/32", "35.157.26.135/32"]
  description       = "Daily ops to secureweb.com"
}

resource "aws_security_group_rule" "mysql_inbound_from_app" {
  type                     = "ingress"
  security_group_id        = module.security_groups.mysql_sg_id
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  source_security_group_id = module.security_groups.asg_sg_id
  description              = "MySQL from App EC2 only"
}









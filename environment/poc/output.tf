output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "app_mysql_private_ip" {
  value = module.database.db_ip
}
variable "domain" {
  type        = string
  description = "For this tf script to work please provide domain name"

}

variable "zone_id" {
  type        = string
  description = "Please provide zone id of your domain"

}


variable "allowed_inbound_cidrs" {
  description = "list of inbound IP to be allowed"
  type        = list(string)
}

variable "region" {
  description = "Region where the environment needs to set up"
}


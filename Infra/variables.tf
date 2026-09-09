variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "public_sn_cidr" {
  type    = string
  default = "10.0.1.0/24"
}

variable "private_sn_cidr" {
  type    = string
  default = "10.0.2.0/24"
}

variable "public_sn_2_cidr" {
  type    = string
  default = "10.0.3.0/24"
}

variable "private_sn_2_cidr" {
  type    = string
  default = "10.0.4.0/24"
}


variable "route_table_cidr_block" {
  type    = string
  default = "0.0.0.0/0"
}

variable "domain_name" {
  type        = string
  description = "domain name"
}

variable "hosted_zone_id" {
  type        = string
  description = "Route 53 hosted zone ID"
}

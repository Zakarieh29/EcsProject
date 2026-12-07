variable "ecr_repository_url" {
  type        = string
  description = "ECR repository URL containing the application image"
}

variable "vpc_id" {
  type = string
}

variable "alb_security_group_id" {
  type = string
}

variable "private_sn_id" {
  type = string
}

variable "private_sn_2_id" {
  type = string
}

variable "target_group_arn" {
  type = string
}
module "vpc" {
  source = "./modules/vpc"

  vpc_cidr               = var.vpc_cidr
  public_sn_cidr         = var.public_sn_cidr
  private_sn_cidr        = var.private_sn_cidr
  public_sn_2_cidr       = var.public_sn_2_cidr
  private_sn_2_cidr      = var.private_sn_2_cidr
  route_table_cidr_block = var.route_table_cidr_block
}


module "route53" {
  source = "./modules/route53"

  domain_name = var.domain_name
}

module "acm" {
  source = "./modules/acm"

  domain_name    = var.app_domain_name
  hosted_zone_id = module.route53.hosted_zone_id
}

module "alb" {
  source = "./modules/alb"

  vpc_id          = module.vpc.vpc_id
  public_sn_id    = module.vpc.public_sn_id
  public_sn_2_id  = module.vpc.public_sn_2_id
  certificate_arn = module.acm.certificate_arn
}

module "ecr" {
  source = "./modules/ecr"

  repository_name = "ecs-assignment"
}

module "ecs" {
  source = "./modules/ecs"

  ecr_repository_url    = module.ecr.repository_url
  vpc_id                = module.vpc.vpc_id
  private_sn_id         = module.vpc.private_sn_id
  private_sn_2_id       = module.vpc.private_sn_2_id
  target_group_arn      = module.alb.target_group_arn
  alb_security_group_id = module.alb.security_group_id
}

resource "aws_route53_record" "app_alias" {
  zone_id = module.route53.hosted_zone_id
  name    = var.app_domain_name
  type    = "A"

  alias {
    name                   = module.alb.alb_dns_name
    zone_id                = module.alb.alb_zone_id
    evaluate_target_health = true
  }
}
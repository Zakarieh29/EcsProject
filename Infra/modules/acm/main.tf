resource "aws_acm_certificate" "acm" {
  domain_name       = var.domain_name
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "Threat-Composer-ACM-Certificate"
  }
}

resource "aws_route53_record" "acm_record" {
  for_each = {
    (var.domain_name) = one(aws_acm_certificate.acm.domain_validation_options)
  }

  allow_overwrite = true

  name    = each.value.resource_record_name
  records = [each.value.resource_record_value]
  type    = each.value.resource_record_type
  zone_id = var.hosted_zone_id
  ttl     = 60
}

resource "aws_acm_certificate_validation" "acm" {
  certificate_arn = aws_acm_certificate.acm.arn

  validation_record_fqdns = [
    for record in aws_route53_record.acm_record :
    record.fqdn
  ]
}



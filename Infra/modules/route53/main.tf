resource "aws_route53_zone" "myapp_hosted_zone" {
  name = var.domain_name

  tags = {
    Name = "myapp-Route53-Zone"
  }
}


terraform {
  backend "s3" {
    bucket       = "terraform-state-ecs-project-961123"
    key          = "ecs-project/terraform.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    use_lockfile = true
  }
}

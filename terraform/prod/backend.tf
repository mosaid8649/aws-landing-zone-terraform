terraform {
  backend "s3" {
    bucket       = "hsaid2004-prod-tfstate-euw2"
    key          = "prod/terraform.tfstate"
    region       = "eu-west-2"
    use_lockfile = true
  }
}
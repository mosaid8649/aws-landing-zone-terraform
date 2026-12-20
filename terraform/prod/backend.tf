terraform {
  backend "s3" {
    bucket       = "hsaid2004s3bucket-prod"
    key          = "prod/terraform.tfstate"
    region       = "eu-west-2"
    use_lockfile = true
  }
}

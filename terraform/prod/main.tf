module "vpc" {
  source = "../modules/vpc"
  name   = "prod-vpc"
  cidr   = "10.1.0.0/16"
  cidr1  = "10.1.0.0/24"
  cidr2  = "10.1.2.0/24"
}
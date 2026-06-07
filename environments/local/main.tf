terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Local state for dev — swap for S3 backend in prod
  backend "local" {
    path = "terraform.tfstate"
  }
}

provider "aws" {
  access_key = "test"
  secret_key = "test"
  region     = var.region

  # Point all services to LocalStack
  endpoints {
    ec2        = "http://localhost:4566"
    s3         = "http://localhost:4566"
    iam        = "http://localhost:4566"
    elbv2      = "http://localhost:4566"
    autoscaling = "http://localhost:4566"
    cloudwatch = "http://localhost:4566"
    logs       = "http://localhost:4566"
    dynamodb   = "http://localhost:4566"
  }

  # Required for LocalStack compatibility
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
}

module "vpc" {
  source = "../../modules/vpc"

  env             = var.env
  vpc_cidr        = var.vpc_cidr
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets
  azs             = var.azs
}

module "alb" {
  source = "../../modules/alb"

  env        = var.env
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.public_subnet_ids
}

module "ec2" {
  source = "../../modules/ec2"

  env              = var.env
  vpc_id           = module.vpc.vpc_id
  subnet_ids       = module.vpc.private_subnet_ids
  alb_sg_id        = module.alb.alb_sg_id
  target_group_arn = module.alb.target_group_arn
  instance_type    = var.instance_type
  min_size         = var.min_size
  max_size         = var.max_size
  desired_capacity = var.desired_capacity
}

locals {

  name = "xapic-lab"
  tags = {
    description = "Demo lab project on cloudfront multi-origin"
    version     = "0.1.0"
    Project     = "Lab"
    ManagedBy   = "Terraform"
    Environment = "dev"
  }
  vpc_cidr = "10.0.0.0/16"
  azs      = slice(data.aws_availability_zones.available.names, 0, 2)
}

data "aws_availability_zones" "available" {}

module "vpc" {
  count  = var.enable_load_balancer_origin ? 1 : 0
  source = "./modules/network"

  name               = local.name
  vpc_cidr           = local.vpc_cidr
  public_subnet_cidr = [for k, v in local.azs : cidrsubnet(local.vpc_cidr, 8, k)]
  availability_zones = local.azs
  alb_sg_id          = module.asg[0].alb_sg_id
  tags               = local.tags
}

module "cloudfront" {
  source = "./modules/cloudfront"

  name                        = local.name
  enable_load_balancer_origin = var.enable_load_balancer_origin
  lb_origin_id                = var.enable_load_balancer_origin ? module.asg[0].lb_origin_id : null
  s3_origin_id                = module.s3.bucket_domain_name
  enable_caching              = var.enable_caching
  acm_certificate_arn         = var.acm_certificate_arn
  domain_name                 = var.domain_name
}

module "asg" {
  count  = var.enable_load_balancer_origin ? 1 : 0
  source = "./modules/asg"

  name               = local.name
  subnet_ids         = module.vpc[0].list_of_subnet_ids
  vpc_id             = module.vpc[0].vpc_id
  security_group_ids = [module.vpc[0].sg_id]
  user_data          = filebase64("./scripts/user-data.sh")

  desired_capacity = 1
  min_size         = 1
  tags             = local.tags
}

module "s3" {
  source = "./modules/s3_bucket"

  name             = local.name
  distribution_arn = module.cloudfront.distribution_arn
}

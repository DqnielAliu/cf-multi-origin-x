output "vpc_id" {
  value = var.enable_load_balancer_origin ? module.vpc[0].vpc_id : "NA"
}

output "CloudFront_Distribution_Domain_Name" {
  value = module.cloudfront.distribution_domain_name
}

output "S3_endpoint" {
  value = module.s3.s3_website_endpoint
}

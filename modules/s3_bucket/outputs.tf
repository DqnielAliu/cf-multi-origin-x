output "full_bucket_name" {
  value = aws_s3_bucket.main.id
}

output "bucket_domain_name" {
  value = aws_s3_bucket.main.bucket_domain_name
}

output "s3_website_endpoint" {
  value = aws_s3_bucket_website_configuration.default.website_endpoint
}

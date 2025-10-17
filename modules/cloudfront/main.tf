locals {
  domain = var.domain_name
}

resource "aws_cloudfront_distribution" "this" {
  enabled             = true
  comment             = "Created from Terraform"
  default_root_object = var.enable_load_balancer_origin ? "index.html" : "en/index.html"

  default_cache_behavior {
    allowed_methods = var.method
    cached_methods  = ["GET", "HEAD"] #var.method

    target_origin_id = var.enable_load_balancer_origin ? var.lb_origin_id : var.s3_origin_id
    cache_policy_id  = var.enable_caching ? var.Managed-CachingOptimized : var.Managed-CachingDisabled
    compress         = true

    viewer_protocol_policy = "allow-all" # allow-all | https-only | redirect-to-https
    min_ttl                = 0
    default_ttl            = 1440
    max_ttl                = 86400
  }

  dynamic "ordered_cache_behavior" {
    for_each = var.path_pattern
    content {
      allowed_methods = var.method
      cache_policy_id = var.enable_caching ? var.Managed-CachingOptimized : var.Managed-CachingDisabled
      cached_methods  = var.method
      compress        = true

      default_ttl = 60
      max_ttl     = 30
      min_ttl     = 15

      path_pattern           = ordered_cache_behavior.value
      smooth_streaming       = false
      target_origin_id       = var.s3_origin_id
      trusted_key_groups     = []
      trusted_signers        = []
      viewer_protocol_policy = "allow-all"
    }
  }

  # Load Balancer Origin
  dynamic "origin" {
    for_each = var.enable_load_balancer_origin ? [1] : []

    content {
      connection_attempts = 3
      connection_timeout  = 10
      domain_name         = var.lb_origin_id
      origin_id           = var.lb_origin_id
      custom_origin_config {
        http_port                = 80
        https_port               = 443
        origin_keepalive_timeout = 5
        origin_protocol_policy   = "http-only" # http-only | https-only | match-viewer
        origin_read_timeout      = 30
        origin_ssl_protocols     = ["TLSv1.2"]
      }
    }
  }

  # S3 Origin
  origin {
    connection_attempts      = 3
    connection_timeout       = 10
    domain_name              = var.s3_origin_id
    origin_id                = var.s3_origin_id
    origin_access_control_id = aws_cloudfront_origin_access_control.s3_bucket.id
  }

  custom_error_response {
    error_caching_min_ttl = 10
    error_code            = 503
    response_code         = 503
    response_page_path    = "/maintenance.html"
  }

  restrictions {
    geo_restriction {
      restriction_type = "whitelist" # whitelist | blacklist | none
      locations        = ["GB", "DE", "NG"]
    }
  }

  aliases = var.acm_certificate_arn != null ? ["sample.${local.domain}", "demo.${local.domain}"] : []

  viewer_certificate {
    cloudfront_default_certificate = var.acm_certificate_arn == null ? true : false
    /*
    minimum_protocol_version:
    Minimum version of the SSL protocol that you want CloudFront to use for HTTPS connections. 
    Can only be set if cloudfront_default_certificate = false
    */
    minimum_protocol_version = var.acm_certificate_arn == null ? "TLSv1" : "TLSv1.2_2021"
    acm_certificate_arn      = var.acm_certificate_arn
    /*
    ssl_support_method:
    How you want CloudFront to serve HTTPS requests. 
    One of vip, sni-only, or static-ip. 
    Required if you specify acm_certificate_arn or iam_certificate_id
    */
    ssl_support_method = var.acm_certificate_arn == null ? "sni-only" : null
  }

  tags = merge(
    var.tags,
    {
      Name = var.name
    }
  )
}

resource "aws_cloudfront_origin_access_control" "s3_bucket" {
  name                              = "${var.name}-s3-OAC}"
  description                       = "OAC for accessing ${var.name} S3 origin"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

variable "name" {
  type        = string
  description = "A unique name prefix for all resources"
  default     = ""
}

variable "tags" {
  type        = map(string)
  description = "A map of tags to apply to all resources"
  default     = {}
}

variable "lb_origin_id" {
  type        = string
  description = "Origin ID of the load balancer"
}

variable "s3_origin_id" {
  type        = string
  description = "Origin ID of the s3 bucket"
}

variable "acm_certificate_arn" {
  type        = string
  default     = null
  description = "ARN of ACM certificate, to set custom SSL certificate"
}

variable "domain_name" {
  type        = string
  description = "Hosted zone name from Route53, e.g. example.com"
  default     = null
}

variable "path_pattern" {
  type    = list(string)
  default = ["/*.jpg", "/maintenance.html", "/blog/*"]
}

variable "method" {
  type    = list(string)
  default = ["GET", "HEAD"]
}

variable "enable_load_balancer_origin" {
  type = bool
}

variable "enable_logging" {
  type        = bool
  description = "Enable logging. If true and logging_bucket is null, a new bucket will be created."
  default     = false
}

variable "logging_bucket" {
  type        = string
  description = "Optional: Use an existing S3 bucket for logs. Required if enable_logging is true and you don't want to create one."
  default     = null
}

variable "enable_force_destroy" {
  description = "Toggle to enable force destroy on S3 buckets"
  type        = bool
  default     = true # Set to true if you want to allow force destroy
}


################
## Toogle caching
################
variable "enable_caching" {
  type        = bool
  description = "Determine which of the below two policies to be used. Usually disabled during testing for convenience"
}

variable "Managed-CachingOptimized" {
  type        = string
  default     = "658327ea-f89d-4fab-a63d-7e88639e58f6"
  description = <<-EOT
    CloudFront managed cache policy: Policy with caching enabled.
    Supports Gzip and Brotli compression.
    EOT
}

variable "Managed-CachingDisabled" {
  type        = string
  default     = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad"
  description = "CloudFront managed cache policy: Policy with caching disabled"
}

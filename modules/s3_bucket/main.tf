
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# Main S3 Bucket
resource "aws_s3_bucket" "main" {
  bucket        = format("static-site-%s", random_string.suffix.result)
  force_destroy = var.enable_force_destroy
}

resource "aws_s3_bucket_public_access_block" "main" {
  bucket                  = aws_s3_bucket.main.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_policy" "main" {
  bucket = aws_s3_bucket.main.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid    = "AllowCloudFrontServicePrincipal",
        Effect = "Allow",

        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ],

        Resource = [
          "${aws_s3_bucket.main.arn}/*"
        ],

        Principal = {
          Service = "cloudfront.amazonaws.com"
        },

        Condition = {
          StringEquals = {
            "AWS:SourceArn" = var.distribution_arn
          }
        }
      }
    ]
  })
}

resource "aws_s3_bucket_versioning" "main" {
  bucket = aws_s3_bucket.main.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_website_configuration" "default" {
  bucket = aws_s3_bucket.main.id
  index_document {
    suffix = "index.html"
  }
  error_document {
    key = "500.html"
  }
}

resource "aws_s3_bucket_cors_configuration" "default" {
  bucket = aws_s3_bucket.main.id

  cors_rule {
    allowed_headers = ["*"]
    allowed_methods = ["GET", "HEAD"]
    allowed_origins = ["*"]
    expose_headers  = ["ETag"]
    max_age_seconds = 3000
  }
}

# Upload site objects to s3 (and mapp file extensions to MIME types)
resource "aws_s3_object" "upload_object" {
  for_each = fileset("${path.module}/objects", "**/*")
  bucket   = aws_s3_bucket.main.id
  key      = each.value
  source   = "${path.module}/objects/${each.value}"
  etag     = filemd5("${path.module}/objects/${each.value}")
  content_type = lookup(
    {
      html = "text/html"
      js   = "application/javascript"
      json = "application/json"
      css  = "text/css"
      png  = "image/png"
      jpg  = "image/jpeg"
      jpeg = "image/jpeg"
      gif  = "image/gif"
      svg  = "image/svg+xml"
      ico  = "image/x-icon"
      txt  = "text/plain"
      pdf  = "application/pdf"
    },
    regex("\\.(.+)$", each.value)[0],
    "application/octet-stream"
  )
}

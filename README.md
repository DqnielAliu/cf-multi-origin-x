# Cloudfront Multi-Origin (ALB, S3)

## Architecture

This project builds a highly available, performant, and secure web architecture using AWS services:

  - Amazon CloudFront to distribute and cache content globally
  - Amazon S3 to host a static frontend website
  - Application Load Balancer (ALB) to serve traffic to the backend application

<div style="text-align:center">
  <img src="./aws_cloudfront_s3_elb.jpg" width="50%" height="50%">
</div>

1. **S3, Static Website Hosting**
    - Stores your static frontend files (HTML, CSS, JS, images).
    - Configured for static website hosting with a public-read blocked, and access only through CloudFront Origin Access Control (OAC).
    - Example: my-website-frontend-bucket
2. **CloudFront, Global CDN**
    - Serves as the single entry point for both frontend and backend.
    - Has two origins:
        - **S3 Origin** — for static assets.
        - **ALB Origin** — for dynamic application requests (API routes).
    - Uses behavior rules to route traffic:
        - **/*** to ALB (for dynamic API)
        - **/*.jpg, /maintenance.html** to S3 (for static site)
3. **Application Load Balancer (ALB)**
    - Handles backend/API traffic routed from CloudFront.
    - Routes requests to EC2 instances (optionally, on-demand or spot instances)
    - Secured via HTTPS using an ACM certificate.

## Code

The terraforcode is written in modules addressing:
- Networking
- S3 static site
- ALB fronting autoscaling group
- Cloudfront distribution

---

> *Caution:* Cost will be involved in creating these resources. For more information, do visit the relavent resource pricing pages as it differs from region to region.
> 
> - *Excluding usage costs this project should cost about $18 per month*
- https://aws.amazon.com/elasticloadbalancing/pricing/
- https://aws.amazon.com/ec2/pricing/
- Cloudfront
---

## To provision the resources in this repository:
1. Clone this repo
2. `terraform init`
3. `terraform plan`
1. `terraform apply`
As no backend is defined, the default backend will be local. Do wait for about 10 minutes for the resources to be fully provisioned.

## Clean-up
Teardown the infrastructure after use to keep costs low.
```bash
terraform destroy

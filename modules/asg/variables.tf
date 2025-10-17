
#####################
## General Naming and Tagging
#####################
variable "name" {
  type        = string
  description = "A unique name prefix for all resources"
  default     = ""
}

variable "environment" {
  type        = string
  description = "Environment of the deployment (e.g., dev, staging, prod)"
  default     = "dev"
}

variable "tags" {
  type        = map(string)
  description = "A map of tags to apply to all resources"
  default     = {}
}

# VPC Configuration
variable "vpc_id" {
  type        = string
  description = "The ID of the VPC to deploy into"
}

variable "subnet_ids" {
  type        = list(string)
  description = "A list of subnet IDs for the Auto Scaling Group"
}

# variable "lb_subnet" {
#   type        = list(string)
#   description = "A list of subnet IDs for the Load Balancer"
# }

#####################
## Auto Scaling Group Configuration
#####################
variable "min_size" {
  type        = number
  description = "Minimum number of instances in the Auto Scaling Group"
  default     = 0
}

variable "max_size" {
  type        = number
  description = "Maximum number of instances in the Auto Scaling Group"
  default     = 2
}

variable "desired_capacity" {
  type        = number
  description = "Desired number of instances in the Auto Scaling Group"
  default     = 1
}

variable "health_check_type" {
  type        = string
  default     = "ELB"
  sensitive   = true
  description = "Controls how health checking is done. Valid values are `EC2` or `ELB`."
}

variable "health_check_grace_period" {
  type        = number
  description = "Time (in seconds) after instance comes into service before ELB health checks begin"
  default     = 300
}

variable "target_group_arns" {
  type        = list(string)
  description = "A list of target group ARNs to attach to the Auto Scaling Group"
  default     = []
}

#####################
## Launch Template Configuration
#####################
variable "ami_id" {
  type        = string
  description = "The ID of the AMI to use for the EC2 instances (optional, will use latest Amazon Linux 2 if not provided)"
  default     = null
}

variable "instance_type" {
  type        = string
  description = "The instance type to use for the EC2 instances"
  default     = "t2.micro"
}

variable "key_name" {
  type        = string
  description = "The name of the EC2 Key Pair to allow SSH access"
  default     = null
}

variable "security_group_ids" {
  type        = list(string)
  description = "A list of security group IDs to attach to the EC2 instances (optional, will create a default SG if not provided)"
  default     = []
}

variable "user_data" {
  type        = string
  description = "Path to the user data script to run on instance launch (optional)"
  default     = null
}

#####################
## Spot Instance Configuration
#####################
variable "enable_spot_instances" {
  type        = bool
  description = "Enable the use of Spot Instances"
  default     = true
}

variable "spot_max_price" {
  type        = string
  description = "The maximum price (in USD) you are willing to pay for Spot Instances"
  default     = "0.0045"
  nullable    = false
  sensitive   = true # Consider if the default is sensitive
}

variable "spot_instance_interruption_behavior" {
  type        = string
  description = "The behavior when a Spot Instance is to be interrupted ('terminate' or 'stop')"
  default     = "terminate"
  validation {
    condition     = contains(["terminate", "stop"], lower(var.spot_instance_interruption_behavior))
    error_message = "spot_instance_interruption_behavior must be either 'terminate' or 'stop'."
  }
}

#####################
## Load Balancer Configuration
#####################
variable "target_type" {
  type        = string
  description = "The target type for the load balancer ('instance' or 'ip')"
  default     = "instance"
  validation {
    condition     = contains(["instance", "ip"], lower(var.target_type))
    error_message = "target_type must be either 'instance' or 'ip'."
  }
}

variable "internal" {
  description = "If true, the LB will be internal. Defaults to `false`"
  type        = bool
  default     = null
}

variable "enable_deletion_protection" {
  description = "If `true`, deletion of the load balancer will be disabled via the AWS API. This will prevent Terraform from deleting the load balancer. Defaults to `false`"
  type        = bool
  default     = false
}

variable "health_check_path" {
  type        = string
  description = "The path for the target group health check"
  default     = "/"
}

variable "enable_logging" {
  type        = bool
  description = "Enable ALB access logging. If true and logging_bucket is null, a new bucket will be created."
  default     = false
}

variable "logging_bucket" {
  type        = string
  description = "Optional: Use an existing S3 bucket for ALB logs. Required if enable_logging is true and you don't want to create one."
  default     = null
}

variable "enable_force_destroy" {
  description = "Toggle to enable force destroy on S3 buckets"
  type        = bool
  default     = true # Set to true if you want to allow force destroy
}


# variable "container_port" { # Consider if this is always 80 or needs to be configurable
#   type        = number
#   description = "The port the application listens on within the container (if using container targets)"
#   default     = 80
# }

variable "enable_stickness" {
  type        = bool
  description = "Enable load balancer stickiness"
  default     = false
}


################
## CloudWatch Agent Configuration
################
variable "aggregation_dimensions" {
  description = "Specifies the dimensions that collected metrics are to be aggregated on."
  type        = list(list(string))

  default = [
    ["InstanceId"],
    ["AutoScalingGroupName"],
  ]
}

variable "cpu_resources" {
  description = "Specifies that per-cpu metrics are to be collected. The only allowed value is *. If you include this field and value, per-cpu metrics are collected."
  type        = string
  default     = "\"resources\": [\"*\"],"
}

variable "disk_resources" {
  description = "Specifies an array of disk mount points. This field limits CloudWatch to collect metrics from only the listed mount points. You can specify * as the value to collect metrics from all mount points. Defaults to the root / mountpount."
  type        = list(string)
  default     = ["/"]
}
variable "metrics_collection_interval" {
  description = <<EOF
  Specifies how often to collect the cpu metrics, overriding the global metrics_collection_interval specified in the agent section of the configuration file. If you set this value below 60 seconds, each metric is collected as a high-resolution metric.
EOF

  type    = string
  default = 10
}

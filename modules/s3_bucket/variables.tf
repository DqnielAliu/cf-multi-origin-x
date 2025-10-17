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

variable "distribution_arn" {
  type = string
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

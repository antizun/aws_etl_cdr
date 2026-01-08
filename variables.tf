variable "aws_region" {
  description = "AWS Region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name prefix"
  type        = string
  default     = "cdr-pipeline"
}

variable "retention_days" {
  description = "Retention days for logs and messages"
  type        = number
  default     = 7
}

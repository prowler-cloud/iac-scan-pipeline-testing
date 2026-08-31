variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "prowler-demo"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "allowed_egress_cidr" {
  description = "CIDR block allowed for outbound traffic (restrict to known destinations)"
  type        = string
  default     = "10.0.0.0/8"
}

variable "allowed_ssh_cidr" {
  description = "CIDR block allowed to reach SSH (port 22); must not be 0.0.0.0/0"
  type        = string
  default     = "10.0.0.0/8"
}

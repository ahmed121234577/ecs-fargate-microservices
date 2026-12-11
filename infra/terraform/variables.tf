variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefix used for naming resources"
  type        = string
  default     = "ecs-microservices"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "service_discovery_domain" {
  description = "Private DNS namespace managed by AWS Cloud Map"
  type        = string
  default     = "service.local"
}

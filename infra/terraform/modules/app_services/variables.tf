variable "project_name" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "alb_security_group_id" {
  type = string
}

variable "tasks_security_group_id" {
  type = string
}

variable "service_discovery_namespace_id" {
  type = string
}

variable "service_discovery_namespace_name" {
  type = string
}

variable "cluster_id" {
  type = string
}

variable "ecr_repository_urls" {
  type = map(string)
}

variable "log_group_names" {
  type = map(string)
}

variable "task_execution_role_arn" {
  type = string
}

variable "task_runtime_role_arn" {
  type = string
}

variable "app_secret_arn" {
  type = string
}

variable "image_tag" {
  type    = string
  default = "latest"
}

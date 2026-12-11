variable "project_name" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "service_names" {
  type    = list(string)
  default = ["auth", "orders", "notifications"]
}

variable "log_retention_days" {
  type    = number
  default = 7
}

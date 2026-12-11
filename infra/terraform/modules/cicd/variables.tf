variable "project_name" {
  type = string
}

variable "cluster_name" {
  type = string
}

variable "service_names" {
  type    = list(string)
  default = ["auth", "orders", "notifications"]
}

variable "alb_listener_arn" {
  type = string
}

variable "alb_test_listener_arn" {
  type = string
}

variable "blue_target_group_names" {
  type = map(string)
}

variable "green_target_group_names" {
  type = map(string)
}

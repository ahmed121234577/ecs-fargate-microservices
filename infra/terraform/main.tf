provider "aws" {
  region = var.aws_region
}

module "network" {
  source = "./modules/network"

  project_name             = var.project_name
  vpc_cidr                 = var.vpc_cidr
  service_discovery_domain = var.service_discovery_domain
}

module "ecs_cluster" {
  source = "./modules/ecs_cluster"

  project_name = var.project_name
  aws_region   = var.aws_region
}

module "app_services" {
  source = "./modules/app_services"

  project_name                     = var.project_name
  aws_region                       = var.aws_region
  vpc_id                           = module.network.vpc_id
  public_subnet_ids                = module.network.public_subnet_ids
  private_subnet_ids               = module.network.private_subnet_ids
  alb_security_group_id            = module.network.alb_security_group_id
  tasks_security_group_id          = module.network.tasks_security_group_id
  service_discovery_namespace_id   = module.network.service_discovery_namespace_id
  service_discovery_namespace_name = module.network.service_discovery_namespace_name
  cluster_id                       = module.ecs_cluster.cluster_id
  ecr_repository_urls              = module.ecs_cluster.ecr_repository_urls
  log_group_names                  = module.ecs_cluster.log_group_names
  task_execution_role_arn          = module.ecs_cluster.task_execution_role_arn
  task_runtime_role_arn            = module.ecs_cluster.task_runtime_role_arn
  app_secret_arn                   = module.ecs_cluster.app_secret_arn
}

module "cicd" {
  source = "./modules/cicd"

  project_name             = var.project_name
  cluster_name             = module.ecs_cluster.cluster_name
  alb_listener_arn         = module.app_services.alb_listener_arn
  alb_test_listener_arn    = module.app_services.alb_test_listener_arn
  blue_target_group_names  = module.app_services.blue_target_group_names
  green_target_group_names = module.app_services.green_target_group_names
}

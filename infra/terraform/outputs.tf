output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer"
  value       = module.app_services.alb_dns_name
}

output "ecr_repository_urls" {
  description = "ECR repository URLs for each microservice"
  value       = module.ecs_cluster.ecr_repository_urls
}

output "service_discovery_fqdns" {
  description = "Internal Cloud Map DNS names for microservices"
  value       = module.app_services.service_discovery_fqdns
}

output "redis_endpoint" {
  description = "ElastiCache Redis primary endpoint"
  value       = module.app_services.redis_endpoint
}

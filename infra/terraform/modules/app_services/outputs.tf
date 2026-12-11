output "alb_dns_name" {
  value = aws_lb.main.dns_name
}

output "alb_listener_arn" {
  value = aws_lb_listener.http.arn
}

output "alb_test_listener_arn" {
  value = aws_lb_listener.test.arn
}

output "blue_target_group_names" {
  value = { for k, tg in aws_lb_target_group.blue : k => tg.name }
}

output "green_target_group_names" {
  value = { for k, tg in aws_lb_target_group.green : k => tg.name }
}

output "service_discovery_fqdns" {
  value = {
    for k in keys(aws_service_discovery_service.services) :
    k => "${k}.${var.service_discovery_namespace_name}"
  }
}

output "redis_endpoint" {
  value = aws_elasticache_cluster.redis.cache_nodes[0].address
}

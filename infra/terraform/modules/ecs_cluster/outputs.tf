output "cluster_id" {
  value = aws_ecs_cluster.main.id
}

output "cluster_name" {
  value = aws_ecs_cluster.main.name
}

output "ecr_repository_urls" {
  value = { for k, repo in aws_ecr_repository.services : k => repo.repository_url }
}

output "log_group_names" {
  value = { for k, lg in aws_cloudwatch_log_group.services : k => lg.name }
}

output "task_execution_role_arn" {
  value = aws_iam_role.task_execution.arn
}

output "task_runtime_role_arn" {
  value = aws_iam_role.task_runtime.arn
}

output "app_secret_arn" {
  value = aws_secretsmanager_secret.app_secrets.arn
}

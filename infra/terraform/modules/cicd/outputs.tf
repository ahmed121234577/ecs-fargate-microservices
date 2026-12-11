output "pipeline_names" {
  value = { for k, p in aws_codepipeline.services : k => p.name }
}

output "artifacts_bucket" {
  value = aws_s3_bucket.artifacts.bucket
}

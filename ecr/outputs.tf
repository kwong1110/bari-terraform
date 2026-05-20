output "repository_urls" {
  description = "ECR 레포지토리 URL 목록 (docker push 시 사용)"
  value       = { for name, repo in aws_ecr_repository.repos : name => repo.repository_url }
}

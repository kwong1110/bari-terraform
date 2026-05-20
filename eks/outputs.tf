output "cluster_name" {
  description = "EKS 클러스터 이름"
  value       = aws_eks_cluster.cluster.name
}

output "cluster_endpoint" {
  description = "EKS 클러스터 API 엔드포인트"
  value       = aws_eks_cluster.cluster.endpoint
}

output "cluster_version" {
  description = "Kubernetes 버전"
  value       = aws_eks_cluster.cluster.version
}

output "kubeconfig_command" {
  description = "kubeconfig 업데이트 명령어"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${aws_eks_cluster.cluster.name} --profile ${var.aws_profile}"
}

output "db_endpoint" {
  description = "DB 접속 엔드포인트 (호스트:포트)"
  value       = aws_db_instance.rds.endpoint
}

output "db_host" {
  description = "DB 호스트 주소"
  value       = aws_db_instance.rds.address
}

output "db_port" {
  description = "DB 포트"
  value       = aws_db_instance.rds.port
}

output "db_name" {
  description = "데이터베이스 이름"
  value       = aws_db_instance.rds.db_name
}

output "db_username" {
  description = "DB 사용자 이름"
  value       = aws_db_instance.rds.username
  sensitive   = true
}

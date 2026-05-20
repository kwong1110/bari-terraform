# ============================================================
# AWS 기본 설정
# ============================================================
variable "aws_region" {
  description = "AWS 리전"
  type        = string
  default     = "ap-northeast-2" # 서울
}

variable "aws_profile" {
  description = "AWS CLI 프로파일 이름 (~/.aws/credentials)"
  type        = string
  default     = "default"
}

# ============================================================
# 보안 그룹 - 접속 허용 IP
# ============================================================
variable "allowed_cidr_blocks" {
  description = "DB 접속을 허용할 CIDR (예: 내 IP만 허용 '1.2.3.4/32' / 전체 허용 '0.0.0.0/0')"
  type        = list(string)
  default     = ["0.0.0.0/0"] # 실습 편의용 전체 허용
}

# ============================================================
# RDS 설정
# ============================================================
variable "db_identifier" {
  description = "RDS 인스턴스 식별자 (콘솔에 표시되는 이름)"
  type        = string
  default     = "bari-db"
}

variable "db_engine_version" {
  description = "MariaDB 버전"
  type        = string
  default     = "10.11"
}

variable "db_name" {
  description = "생성할 데이터베이스 이름"
  type        = string
  default     = "bari"
}

# ============================================================
# DB 인증 정보 (terraform.tfvars 에 작성 - 절대 커밋 금지!)
# ============================================================
variable "db_username" {
  description = "DB 마스터 사용자 이름"
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "DB 마스터 비밀번호 (8자 이상)"
  type        = string
  sensitive   = true
}

# ============================================================
# 태그
# ============================================================
variable "tags" {
  description = "리소스에 붙일 태그"
  type        = map(string)
  default = {
    Project     = "bari"
    Environment = "dev"
    ManagedBy   = "terraform"
    Owner       = "your-name"
  }
}

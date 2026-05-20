# ============================================================
# AWS 기본 설정
# ============================================================
variable "aws_region" {
  description = "AWS 리전"
  type        = string
  default     = "ap-northeast-2"
}

variable "aws_profile" {
  description = "AWS CLI 프로파일 이름"
  type        = string
  default     = "default"
}

# ============================================================
# EKS 클러스터
# ============================================================
variable "cluster_role_name" {
  description = "기존 EKS 클러스터 IAM 역할 이름 (AWS 콘솔 > IAM > 역할에서 확인)"
  type        = string
}

variable "cluster_name" {
  description = "EKS 클러스터 이름"
  type        = string
  default     = "bari-cluster"
}

# ============================================================
# 노드 그룹
# ============================================================
variable "node_role_name" {
  description = "기존 노드 그룹 IAM 역할 이름 (AWS 콘솔 > IAM > 역할에서 확인)"
  type        = string
}

variable "node_group_name" {
  description = "노드 그룹 이름"
  type        = string
  default     = "bari-node-group"
}

variable "node_instance_type" {
  description = "노드 EC2 인스턴스 타입"
  type        = string
  default     = "t3.medium"
}

variable "node_desired_size" {
  description = "노드 희망 수량"
  type        = number
  default     = 2
}

variable "node_min_size" {
  description = "노드 최소 수량"
  type        = number
  default     = 1
}

variable "node_max_size" {
  description = "노드 최대 수량"
  type        = number
  default     = 3
}

# ============================================================
# Kubernetes Secret 값 (terraform.tfvars 에 작성 - 절대 커밋 금지!)
# ============================================================
variable "db_host" {
  description = "DB 호스트 주소 (db/ 폴더에서 terraform output db_host 로 확인)"
  type        = string
}

variable "db_port" {
  description = "DB 포트"
  type        = string
  default     = "3306"
}

variable "db_name" {
  description = "DB 이름"
  type        = string
  default     = "bari"
}

variable "db_username" {
  description = "DB 사용자 이름"
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "DB 비밀번호"
  type        = string
  sensitive   = true
}

variable "jwt_secret" {
  description = "JWT 시크릿 키"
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

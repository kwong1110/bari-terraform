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

variable "repository_names" {
  description = "생성할 ECR 레포지토리 이름 목록"
  type        = list(string)
  default = [
    "api-gateway",
    "discount-service",
    "inventory-service",
    "order-service",
    "store-service",
    "user-service",
    "product-service",
  ]
}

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

terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile
}

# ============================================================
# Default VPC / 서브넷 자동 감지 (직접 입력 불필요)
# ============================================================
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# ============================================================
# 보안 그룹
# ============================================================
resource "aws_security_group" "rds" {
  name        = "${var.db_identifier}-sg"
  description = "Security group for ${var.db_identifier}"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "MariaDB port"
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.db_identifier}-sg" })
}

# ============================================================
# 서브넷 그룹
# ============================================================
resource "aws_db_subnet_group" "rds" {
  name        = "${var.db_identifier}-subnet-group"
  description = "Subnet group for ${var.db_identifier}"
  subnet_ids  = data.aws_subnets.default.ids

  tags = merge(var.tags, { Name = "${var.db_identifier}-subnet-group" })
}

# ============================================================
# RDS - MariaDB (프리티어 / 손쉬운 생성 기준)
# ============================================================
resource "aws_db_instance" "rds" {
  identifier        = var.db_identifier
  engine            = "mariadb"
  engine_version    = var.db_engine_version
  instance_class    = "db.t3.micro" # 프리티어
  allocated_storage = 20
  storage_type      = "gp2"

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  db_subnet_group_name   = aws_db_subnet_group.rds.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  publicly_accessible     = true  # 콘솔에서 수동 변경했던 항목 - 처음부터 활성화
  skip_final_snapshot     = true  # destroy 시 스냅샷 없이 바로 삭제
  deletion_protection     = false # destroy 가능하도록
  multi_az                = false
  backup_retention_period = 0     # 자동 백업 OFF
  storage_encrypted       = false

  tags = merge(var.tags, { Name = var.db_identifier })
}

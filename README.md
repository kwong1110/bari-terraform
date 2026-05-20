# Bari Terraform - AWS 실습 리소스 관리

교육용 AWS 계정의 리소스를 명령어 하나로 생성/삭제하기 위한 Terraform 코드입니다.

## 디렉토리 구조

```
bari-terraform/
├── db/                          # RDS (MariaDB)
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── Makefile                 # apply/destroy + Discord 알림
│   ├── .env.example
│   ├── terraform.tfvars.example
│   └── terraform.tfvars         # 실제 설정값 (gitignore - 직접 생성)
├── eks/                         # EKS 클러스터 + 노드그룹 + ingress-nginx
│   ├── main.tf
│   ├── k8s.tf                   # namespace, secret, ingress-nginx
│   ├── variables.tf
│   ├── outputs.tf
│   ├── Makefile                 # apply/destroy + Discord 알림
│   ├── .env.example
│   ├── terraform.tfvars.example
│   └── terraform.tfvars         # 실제 설정값 (gitignore - 직접 생성)
├── ecr/                         # ECR 프라이빗 레포지토리
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── Makefile                 # apply/destroy + Discord 알림
│   └── .env.example
└── .gitignore
```

---

## 사전 준비

### 1. 필수 도구 설치

```bash
brew install terraform
brew install awscli
brew install kubectl
```

### 2. AWS CLI 자격증명 설정

```bash
aws configure
```

| 항목 | 값 |
|------|-----|
| AWS Access Key ID | 교육 계정의 Access Key |
| AWS Secret Access Key | 교육 계정의 Secret Key |
| Default region name | `ap-northeast-2` |
| Default output format | `json` |

설정 확인:
```bash
aws sts get-caller-identity
```

---

## 보안 - 민감 정보 관리

```
terraform.tfvars.example  ← 깃에 올라감 (비밀번호 없는 템플릿)
terraform.tfvars          ← 깃에 안 올라감 (실제 비밀번호 있음)
.env.example              ← 깃에 올라감 (Webhook URL 없는 템플릿)
.env                      ← 깃에 안 올라감 (실제 Webhook URL 있음)
```

---

## Discord 알림 설정

Discord 서버 → 채널 우클릭 → 채널 편집 → 연동 → 웹후크 → 새 웹후크 → URL 복사

각 폴더의 `.env` 파일에 URL 입력:
```bash
cp .env.example .env
# .env 열어서 DISCORD_WEBHOOK_URL 입력
```

---

## DB (RDS MariaDB)

### 처음 세팅

```bash
cd db/
cp terraform.tfvars.example terraform.tfvars
cp .env.example .env
```

`terraform.tfvars` 수정:
```hcl
db_username = "bari"
db_password = "YourPassword123!"
```

### 생성 (수업 시작 전)

```bash
make init   # 처음 한 번만
make apply  # yes 입력 → 완료 시 Discord 알림
```

완료 후 접속 정보 출력:
```
db_endpoint = "bari-db.xxxx.ap-northeast-2.rds.amazonaws.com:3306"
db_host     = "bari-db.xxxx.ap-northeast-2.rds.amazonaws.com"
db_port     = 3306
db_name     = "bari"
```

접속 확인:
```bash
mysql -h <db_host> -u bari -p bari
```

### 삭제 (수업 종료 후)

```bash
make destroy  # yes 입력 → 약 5분 내 삭제 + Discord 알림
```

### 명령어

| 명령어 | 설명 |
|--------|------|
| `make init` | 초기화 (처음 한 번) |
| `make plan` | 변경사항 미리 보기 |
| `make apply` | DB 생성 + Discord 알림 |
| `make destroy` | DB 삭제 + Discord 알림 |
| `make output` | 접속 정보 다시 출력 |

---

## ECR (프라이빗 레포지토리)

생성되는 레포지토리 목록:
- `api-gateway`
- `discount-service`
- `inventory-service`
- `order-service`
- `store-service`
- `user-service`
- `product-service`

레포지토리 추가/제거는 [ecr/variables.tf](ecr/variables.tf)의 `repository_names` 목록만 수정하면 됩니다.

### 처음 세팅

```bash
cd ecr/
cp .env.example .env
```

### 생성

```bash
make init   # 처음 한 번만
make apply  # yes 입력 → 완료 시 Discord 알림
```

완료 후 레포지토리 URL 출력:
```
repository_urls = {
  "api-gateway" = "123456789.dkr.ecr.ap-northeast-2.amazonaws.com/api-gateway"
  ...
}
```

### 삭제

```bash
make destroy  # yes 입력 → 완료 시 Discord 알림
```

### 명령어

| 명령어 | 설명 |
|--------|------|
| `make init` | 초기화 (처음 한 번) |
| `make plan` | 변경사항 미리 보기 |
| `make apply` | ECR 전체 생성 + Discord 알림 |
| `make destroy` | ECR 전체 삭제 + Discord 알림 |
| `make output` | 레포지토리 URL 출력 |

---

## EKS

`terraform apply` 한 번으로 아래 순서로 자동 생성됩니다:

```
1. EKS 클러스터 생성
2. 노드그룹 생성
   ├── namespace 'bari' 생성
   ├── bari-app-secrets 생성 (DB_HOST, DB_PORT, DB_NAME, DB_USERNAME, DB_PASSWORD)
   └── ingress-nginx 설치 (controller-v1.8.1)
```

### 처음 세팅

```bash
cd eks/
cp terraform.tfvars.example terraform.tfvars
cp .env.example .env
```

`terraform.tfvars` 수정:
```hcl
cluster_role_name = "기존-클러스터-역할-이름"   # IAM > 역할에서 확인
node_role_name    = "기존-노드-역할-이름"        # IAM > 역할에서 확인

# DB 정보: cd ../db && terraform output
db_host     = "bari-db.xxxx.ap-northeast-2.rds.amazonaws.com"
db_username = "bari"
db_password = "YourPassword123!"
```

### 생성 (수업 시작 전)

```bash
make init        # 처음 한 번만
make apply       # yes 입력 → 약 15~20분 소요 → 완료 시 Discord 알림
make kubeconfig  # kubectl 연결 (apply 완료 후)
```

생성 확인:
```bash
kubectl get nodes
kubectl get secret -n bari
kubectl get all -n ingress-nginx
```

### 삭제 (수업 종료 후)

```bash
make destroy  # yes 입력 → 완료 시 Discord 알림
```

### 명령어

| 명령어 | 설명 |
|--------|------|
| `make init` | 초기화 (처음 한 번) |
| `make plan` | 변경사항 미리 보기 |
| `make apply` | EKS 전체 생성 + Discord 알림 |
| `make kubeconfig` | kubectl 연결 설정 |
| `make destroy` | EKS 전체 삭제 + Discord 알림 |
| `make output` | 클러스터 정보 출력 |

---

## 문제 해결

### `Error: No valid credential sources found`
→ `aws configure` 재실행

### `Error: no matching VPC found`
→ Default VPC가 없는 경우:
```bash
aws ec2 create-default-vpc
```

### 서브넷이 없을 때
→ Default 서브넷 생성:
```bash
aws ec2 create-default-subnet --availability-zone ap-northeast-2a
aws ec2 create-default-subnet --availability-zone ap-northeast-2b
aws ec2 create-default-subnet --availability-zone ap-northeast-2c
```

### `Error: InvalidParameterValue: The parameter MasterUserPassword`
→ 비밀번호가 8자 미만이거나 `@`, `/`, `"` 등 허용되지 않는 특수문자 포함

### Discord 알림이 안 올 때
→ `.env` 파일에 `DISCORD_WEBHOOK_URL` 확인

### EKS - ingress-nginx 설치 실패
→ 노드가 Ready 상태인지 확인 후 재시도:
```bash
kubectl get nodes
make kubeconfig
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.1/deploy/static/provider/aws/deploy.yaml
```

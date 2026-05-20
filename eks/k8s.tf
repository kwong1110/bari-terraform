# ============================================================
# Namespace 목록
# ============================================================
locals {
  namespaces = [
    "product-service",
    "user-service",
    "order-service",
    "store-service",
    "discount-service",
    "inventory-service",
    "gateway",
  ]
}

resource "kubernetes_namespace" "services" {
  for_each = toset(local.namespaces)

  metadata {
    name = each.value
  }

  depends_on = [aws_eks_node_group.node_group]
}

# ============================================================
# Secret - bari-app-secrets (모든 namespace에 동일하게 생성)
# ============================================================
resource "kubernetes_secret" "bari_app_secrets" {
  for_each = toset(local.namespaces)

  metadata {
    name      = "bari-app-secrets"
    namespace = each.value
  }

  data = {
    DB_HOST     = var.db_host
    DB_PORT     = var.db_port
    DB_NAME     = var.db_name
    DB_USERNAME = var.db_username
    DB_PASSWORD = var.db_password
    JWT_SECRET  = var.jwt_secret
  }

  type = "Opaque"

  depends_on = [kubernetes_namespace.services]
}

# ============================================================
# Ingress Controller - nginx
# kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.1/deploy/static/provider/aws/deploy.yaml
# ============================================================
resource "null_resource" "ingress_nginx" {
  depends_on = [aws_eks_node_group.node_group]

  provisioner "local-exec" {
    command = <<-EOT
      echo "[1/3] kubeconfig 업데이트..."
      aws eks update-kubeconfig \
        --region ${var.aws_region} \
        --name ${aws_eks_cluster.cluster.name} \
        --profile ${var.aws_profile}

      echo "[2/3] ingress-nginx 설치..."
      kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.1/deploy/static/provider/aws/deploy.yaml

      echo "[3/3] ingress-nginx 파드 Ready 대기 (최대 5분)..."
      kubectl wait --namespace ingress-nginx \
        --for=condition=ready pod \
        --selector=app.kubernetes.io/component=controller \
        --timeout=300s
    EOT
  }

  # destroy 시 ingress-nginx 제거 + 파드 강제 삭제
  provisioner "local-exec" {
    when    = destroy
    command = <<-EOT
      kubectl delete -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.1/deploy/static/provider/aws/deploy.yaml --ignore-not-found=true --timeout=60s || true
      kubectl delete pod -n ingress-nginx --all --force --grace-period=0 || true
    EOT
  }
}

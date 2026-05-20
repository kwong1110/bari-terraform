-include .env
export

define notify
	@curl -s -o /dev/null -X POST "$(DISCORD_WEBHOOK_URL)" \
		-H "Content-Type: application/json" \
		-d "{\"content\": \"$(1)\"}"
endef

define notify_embed
	@curl -s -o /dev/null -X POST "$(DISCORD_WEBHOOK_URL)" \
		-H "Content-Type: application/json" \
		-d "{\"embeds\": [{\"title\": \"$(1)\", \"color\": $(2), \"description\": \"$(3)\"}]}"
endef

# ============================================================

init:
	terraform init

plan:
	terraform plan

## EKS 클러스터 + 노드그룹 + namespace + secret 생성
apply:
	$(call notify,[EKS] 클러스터 생성을 시작합니다... (약 15~20분 소요))
	@terraform apply; \
	EXIT_CODE=$$?; \
	if [ $$EXIT_CODE -eq 0 ]; then \
		CLUSTER=$$(terraform output -raw cluster_name 2>/dev/null); \
		ENDPOINT=$$(terraform output -raw cluster_endpoint 2>/dev/null); \
		curl -s -o /dev/null -X POST "$(DISCORD_WEBHOOK_URL)" \
			-H "Content-Type: application/json" \
			-d "{\"embeds\": [{\"title\": \"EKS 생성 완료\", \"color\": 3066993, \"fields\": [{\"name\": \"클러스터\", \"value\": \"$$CLUSTER\"}, {\"name\": \"Endpoint\", \"value\": \"$$ENDPOINT\"}, {\"name\": \"포함된 작업\", \"value\": \"namespace bari / bari-app-secrets / ingress-nginx\"}, {\"name\": \"kubeconfig 업데이트\", \"value\": \"make kubeconfig\"}]}]}"; \
	else \
		curl -s -o /dev/null -X POST "$(DISCORD_WEBHOOK_URL)" \
			-H "Content-Type: application/json" \
			-d "{\"embeds\": [{\"title\": \"EKS 생성 실패\", \"color\": 15158332, \"description\": \"terraform apply 중 오류가 발생했습니다.\"}]}"; \
	fi; \
	exit $$EXIT_CODE

## kubeconfig 업데이트 (apply 후 실행)
kubeconfig:
	@KUBECONFIG_CMD=$$(terraform output -raw kubeconfig_command 2>/dev/null); \
	echo "Running: $$KUBECONFIG_CMD"; \
	eval $$KUBECONFIG_CMD
	@echo "kubectl 연결 확인..."
	kubectl get nodes

## EKS 전체 삭제
destroy:
	$(call notify,[EKS] 클러스터 삭제를 시작합니다...)
	@terraform destroy; \
	EXIT_CODE=$$?; \
	if [ $$EXIT_CODE -eq 0 ]; then \
		curl -s -o /dev/null -X POST "$(DISCORD_WEBHOOK_URL)" \
			-H "Content-Type: application/json" \
			-d "{\"embeds\": [{\"title\": \"EKS 삭제 완료\", \"color\": 3066993, \"description\": \"모든 EKS 리소스가 삭제되었습니다.\"}]}"; \
	else \
		curl -s -o /dev/null -X POST "$(DISCORD_WEBHOOK_URL)" \
			-H "Content-Type: application/json" \
			-d "{\"embeds\": [{\"title\": \"EKS 삭제 실패\", \"color\": 15158332, \"description\": \"terraform destroy 중 오류가 발생했습니다.\"}]}"; \
	fi; \
	exit $$EXIT_CODE

output:
	terraform output

.PHONY: init plan apply kubeconfig destroy output

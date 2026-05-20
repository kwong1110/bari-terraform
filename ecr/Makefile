-include .env
export

define notify
	@curl -s -o /dev/null -X POST "$(DISCORD_WEBHOOK_URL)" \
		-H "Content-Type: application/json" \
		-d "{\"content\": \"$(1)\"}"
endef

init:
	terraform init

plan:
	terraform plan

## ECR 레포지토리 전체 생성
apply:
	$(call notify,[ECR] 레포지토리 생성을 시작합니다...)
	@terraform apply; \
	EXIT_CODE=$$?; \
	if [ $$EXIT_CODE -eq 0 ]; then \
		REPOS="- api-gateway\n- discount-service\n- inventory-service\n- order-service\n- store-service\n- user-service\n- product-service"; \
		curl -s -o /dev/null -X POST "$(DISCORD_WEBHOOK_URL)" \
			-H "Content-Type: application/json" \
			-d "{\"embeds\": [{\"title\": \"ECR 생성 완료\", \"color\": 3066993, \"description\": \"$$REPOS\"}]}"; \
	else \
		curl -s -o /dev/null -X POST "$(DISCORD_WEBHOOK_URL)" \
			-H "Content-Type: application/json" \
			-d "{\"embeds\": [{\"title\": \"ECR 생성 실패\", \"color\": 15158332, \"description\": \"terraform apply 중 오류가 발생했습니다.\"}]}"; \
	fi; \
	exit $$EXIT_CODE

## ECR 레포지토리 전체 삭제
destroy:
	$(call notify,[ECR] 레포지토리 삭제를 시작합니다...)
	@terraform destroy; \
	EXIT_CODE=$$?; \
	if [ $$EXIT_CODE -eq 0 ]; then \
		REPOS="- api-gateway\n- discount-service\n- inventory-service\n- order-service\n- store-service\n- user-service\n- product-service"; \
		curl -s -o /dev/null -X POST "$(DISCORD_WEBHOOK_URL)" \
			-H "Content-Type: application/json" \
			-d "{\"embeds\": [{\"title\": \"ECR 삭제 완료\", \"color\": 3066993, \"description\": \"$$REPOS\"}]}"; \
	else \
		curl -s -o /dev/null -X POST "$(DISCORD_WEBHOOK_URL)" \
			-H "Content-Type: application/json" \
			-d "{\"embeds\": [{\"title\": \"ECR 삭제 실패\", \"color\": 15158332, \"description\": \"terraform destroy 중 오류가 발생했습니다.\"}]}"; \
	fi; \
	exit $$EXIT_CODE

output:
	terraform output

.PHONY: init plan apply destroy output

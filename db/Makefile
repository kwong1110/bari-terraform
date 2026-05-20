# .env 파일에서 DISCORD_WEBHOOK_URL 로드
-include .env
export

# ============================================================
# Discord 알림 함수
# ============================================================
define notify
	@curl -s -o /dev/null -X POST "$(DISCORD_WEBHOOK_URL)" \
		-H "Content-Type: application/json" \
		-d "{\"content\": \"$(1)\"}"
endef

# ============================================================
# 명령어
# ============================================================

## terraform init (처음 한 번만)
init:
	terraform init

## 변경사항 미리 보기
plan:
	terraform plan

## DB 생성
apply:
	$(call notify,[DB] 생성을 시작합니다...)
	@terraform apply; \
	EXIT_CODE=$$?; \
	if [ $$EXIT_CODE -eq 0 ]; then \
		ENDPOINT=$$(terraform output -raw db_endpoint 2>/dev/null); \
		curl -s -o /dev/null -X POST "$(DISCORD_WEBHOOK_URL)" \
			-H "Content-Type: application/json" \
			-d "{\"embeds\": [{\"title\": \"DB 생성 완료\", \"color\": 3066993, \"fields\": [{\"name\": \"Endpoint\", \"value\": \"$$ENDPOINT\"}]}]}"; \
	else \
		curl -s -o /dev/null -X POST "$(DISCORD_WEBHOOK_URL)" \
			-H "Content-Type: application/json" \
			-d "{\"embeds\": [{\"title\": \"DB 생성 실패\", \"color\": 15158332, \"description\": \"terraform apply 중 오류가 발생했습니다.\"}]}"; \
	fi; \
	exit $$EXIT_CODE

## DB 삭제
destroy:
	$(call notify,[DB] 삭제를 시작합니다...)
	@terraform destroy; \
	EXIT_CODE=$$?; \
	if [ $$EXIT_CODE -eq 0 ]; then \
		curl -s -o /dev/null -X POST "$(DISCORD_WEBHOOK_URL)" \
			-H "Content-Type: application/json" \
			-d "{\"embeds\": [{\"title\": \"DB 삭제 완료\", \"color\": 3066993, \"description\": \"모든 DB 리소스가 삭제되었습니다.\"}]}"; \
	else \
		curl -s -o /dev/null -X POST "$(DISCORD_WEBHOOK_URL)" \
			-H "Content-Type: application/json" \
			-d "{\"embeds\": [{\"title\": \"DB 삭제 실패\", \"color\": 15158332, \"description\": \"terraform destroy 중 오류가 발생했습니다.\"}]}"; \
	fi; \
	exit $$EXIT_CODE

## 접속 정보 출력
output:
	terraform output

.PHONY: init plan apply destroy output

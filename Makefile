# BookFlow — DevOps Portfolio Makefile
# 모든 명령은 Ubuntu 24.04 + 16GB RAM 기준으로 작성됨.
# 단계적 기동 원칙: lite → events → observability → fullstack 순으로 RAM 여유에 맞춰 추가.

CLUSTER ?= bookflow
NAMESPACE ?= bookflow
K3S_VERSION ?= v1.35.2-k3s1

.DEFAULT_GOAL := help

# ────────────────────────────────────────────────────────────────────
# Help
# ────────────────────────────────────────────────────────────────────
.PHONY: help
help:
	@echo "BookFlow Makefile targets:"
	@echo "  make bootstrap          - k3d 클러스터 + 네임스페이스 생성"
	@echo "  make demo-lite          - 4 services + PG ×4 (≈3GB RAM)"
	@echo "  make demo-events        - + Strimzi Kafka cluster (≈+2GB)"
	@echo "  make demo-observability - + kube-prometheus-stack (≈+1.5GB)"
	@echo "  make demo-fullstack     - + Istio + ArgoCD + Falco (≈+2.5GB) — 면접 데모 용"
	@echo "  make verify-versions    - 도구 버전 게이트 (NFR-VER)"
	@echo "  make verify-dns         - 서비스 DNS 검증 (B1.2.1)"
	@echo "  make verify-netpol      - NetworkPolicy 매트릭스 검증 (A1.3.3)"
	@echo "  make destroy            - k3d 클러스터 삭제"

# ────────────────────────────────────────────────────────────────────
# Bootstrap
# ────────────────────────────────────────────────────────────────────
.PHONY: bootstrap
bootstrap: verify-versions
	@bash scripts/bootstrap.sh "$(CLUSTER)" "$(NAMESPACE)" "$(K3S_VERSION)"

.PHONY: verify-versions
verify-versions:
	@bash scripts/check-versions.sh

# ────────────────────────────────────────────────────────────────────
# Demo stages — RAM 여유에 맞춰 단계적으로 기동
# ────────────────────────────────────────────────────────────────────
.PHONY: demo-lite
demo-lite:
	@echo "[demo-lite] PG ×4 + 4 services 기동 — Sprint 2 산출물"
	@kubectl -n $(NAMESPACE) apply -k infra/k8s/databases || true
	@kubectl -n $(NAMESPACE) rollout status sts -l app.kubernetes.io/component=db --timeout=300s || true

.PHONY: demo-events
demo-events:
	@echo "[demo-events] Strimzi Kafka 기동 — Sprint 3 산출물"
	@kubectl apply -f https://strimzi.io/install/latest?namespace=$(NAMESPACE) || true
	@kubectl -n $(NAMESPACE) apply -k infra/kafka || true

.PHONY: demo-observability
demo-observability:
	@echo "[demo-observability] kube-prometheus-stack 기동 — Sprint 6 산출물"
	@helm repo add prometheus-community https://prometheus-community.github.io/helm-charts >/dev/null 2>&1 || true
	@helm repo update >/dev/null
	@helm upgrade --install kps prometheus-community/kube-prometheus-stack \
		-n monitoring --create-namespace \
		--version 84.5.0 \
		-f infra/helm/kube-prometheus-stack-values.yaml || true

.PHONY: demo-fullstack
demo-fullstack: demo-events demo-observability
	@echo "[demo-fullstack] 16GB RAM 한계 근접 — 다른 무거운 앱은 종료 권장"
	@echo "  → Istio ambient + ArgoCD + Argo Rollouts + OPA Gatekeeper + Falco 순으로 적용"
	@bash scripts/install-istio.sh || true
	@bash scripts/install-argocd.sh || true
	@bash scripts/install-gatekeeper.sh || true
	@bash scripts/install-falco.sh || true

# ────────────────────────────────────────────────────────────────────
# Verification helpers
# ────────────────────────────────────────────────────────────────────
.PHONY: verify-dns verify-netpol
verify-dns:
	@bash scripts/verify-dns.sh "$(NAMESPACE)"

verify-netpol:
	@bash scripts/verify-netpol.sh "$(NAMESPACE)"

# ────────────────────────────────────────────────────────────────────
# Teardown
# ────────────────────────────────────────────────────────────────────
.PHONY: destroy
destroy:
	@k3d cluster delete $(CLUSTER) || true

# BookFlow — DevOps 엔지니어 포트폴리오 (MSA × DevSecOps)

> **목적**: DevOps 직무 역량(CI/CD, IaC, K8s, 서비스 메시, 관측, 보안, 카오스, 런북, ADR)을
> 한 번에 시연하는 **온라인 클래스/코스 예약 플랫폼** MSA 데모.
> 비즈니스 로직은 데모용 mock 수준이며, 모든 결정의 기준은 **"채용 담당자가 DevOps 역량을 잘 볼 수 있는가?"** 이다.

[![CI](https://img.shields.io/badge/CI-GitHub_Actions-blue)]() [![License](https://img.shields.io/badge/License-MIT-green)]() [![Cost](https://img.shields.io/badge/Cost-%240-success)]()

---

## 1. 도메인 (서비스 컨텍스트)

| 서비스 | 책임 | 기술 |
|---|---|---|
| `user-service` | 수강생 계정·JWT 발급 | Spring Boot 3.5 / JDK 21 |
| `course-service` | 코스 카탈로그·일정 (booking-service의 의존 서비스) | Spring Boot 3.5 |
| `booking-service` | 수강 신청, **Event Sourcing 적용** | Spring Boot 3.5 |
| `notification-service` | 이메일/SMS mock (Kafka consumer) | Spring Boot 3.5 |

이벤트 흐름:

```
[user] --HTTP--> [api-gateway] --HTTP--> [booking-service]
                                              |
                                              | Kafka: booking.created
                                              v
                                       [notification-service] (mock email)
                                              ^
                                              | Kafka: booking.confirmed
[booking-service] --REST/CB--> [course-service]
        (Resilience4j Circuit Breaker + Fallback on course-service down)
```

> 도메인 자체는 기술 시연을 위한 wrapper다.
> 의료/이커머스/이벤트 티켓팅 등 어느 도메인으로 갈아 끼워도 동일한 DevOps 산출물이 도출되도록 설계되었다.

---

## 2. 비용 정책 (NFR-COST)

본 프로젝트의 **모든 구성은 0원**으로 동작한다.

| 영역 | 무료 수단 |
|---|---|
| 로컬 K8s | k3d (k3s 기반) — 16GB RAM에서 가장 가벼움 |
| CI/CD | GitHub Actions (퍼블릭 리포 무료 분) |
| 정적 분석 | SonarCloud (퍼블릭 리포 무료) — 또는 자가 호스팅 SonarQube CB 26.4.0 |
| 컨테이너 레지스트리 | GitHub Container Registry (`ghcr.io`) |
| 알림 | Slack Free Plan + Incoming Webhook |
| 관측 | kube-prometheus-stack (오픈소스) |
| 보안 | Trivy / OWASP ZAP / OPA Gatekeeper / Falco (모두 OSS) |
| GitOps | ArgoCD + Argo Rollouts (OSS, 자가 호스팅) |

---

## 3. 검증된 기술 스택 (2026-05 기준 stable)

| 영역 | 도구 | 버전 |
|---|---|---|
| Kubernetes | k3d (k3s) | v1.35.x |
| 서비스 메시 | Istio | 1.29.2 (ambient) |
| GitOps / Progressive Delivery | ArgoCD / Argo Rollouts | 3.3.x / 1.9 GA |
| 메시지 브로커 | Strimzi Kafka (KRaft) | 0.51.0 |
| 이벤트 기반 오토스케일 | KEDA | 2.19.0 |
| 관측 | kube-prometheus-stack | 84.5.0 |
| 정책 | OPA Gatekeeper | 3.21.x |
| 컨테이너/IaC 보안 | Trivy | 0.70.0 |
| 런타임 보안 | Falco (eBPF) | 0.43.0 |
| 정적 분석 | SonarCloud (또는 SonarQube CB) | 26.4.0 |
| DAST | OWASP ZAP | 2.17.0 |
| 애플리케이션 | Spring Boot / JDK | 3.5.x / 21 LTS |
| 회복 탄력성 | Resilience4j | 2.2.0 |

> 자세한 R-ID ↔ 도구 매핑은 [`docs/traceability-matrix.md`](docs/traceability-matrix.md) 참고.
> 버전 갱신 전에는 반드시 [`CLAUDE.md`](CLAUDE.md) A-2 규칙에 따라 공식 릴리스 노트를 재확인한다.

---

## 4. 빠른 시작 (Quick Start)

> 호스트: **Ubuntu 24.04** (WSL2 가능), 가용 RAM **15.7GB**

### 4.1. 사전 준비

```bash
# Ubuntu 24.04 패키지 설치
sudo apt-get update
sudo apt-get install -y curl git make jq apt-transport-https ca-certificates gnupg

# Docker (Engine 27.x 이상)
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker "$USER" && newgrp docker

# kubectl, helm, k3d
curl -L https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl -o /tmp/kubectl
sudo install -m 0755 /tmp/kubectl /usr/local/bin/kubectl
curl https://baltocdn.com/helm/signing.asc | gpg --dearmor | sudo tee /usr/share/keyrings/helm.gpg > /dev/null
echo "deb [signed-by=/usr/share/keyrings/helm.gpg] https://baltocdn.com/helm/stable/debian/ all main" | sudo tee /etc/apt/sources.list.d/helm-stable-debian.list
sudo apt-get update && sudo apt-get install -y helm
curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash
```

**검증**:
```bash
docker version | head -3
kubectl version --client=true -o yaml | head -5
helm version --short
k3d version
```

### 4.2. 부트스트랩 (단일 명령)

```bash
make bootstrap   # k3d 클러스터 + 네임스페이스 + ServiceAccount + 기본 매니페스트
make demo-lite   # 4 services + PG ×4 (≈3GB RAM)
```

> 무거운 컴포넌트는 단계적으로 띄운다. `make demo-events` (Kafka), `make demo-observability` (관측 스택), `make demo-fullstack` (Istio+ArgoCD+Falco) 순서로 메모리 여유에 맞춰 추가.

### 4.3. 빠른 동작 확인

```bash
# JWT 발급
TOKEN=$(curl -s -X POST http://bookflow.local/api/auth/login -d '{"u":"demo","p":"demo"}' -H 'content-type: application/json' | jq -r .token)

# 코스 예약
curl -X POST http://bookflow.local/api/bookings \
  -H "authorization: Bearer $TOKEN" -H 'content-type: application/json' \
  -d '{"courseId":"k8s-101"}'
```

자세한 데모 시나리오 → [`docs/runbooks/`](docs/runbooks/) (각 R-ID별 검증 절차).

---

## 5. 요구사항 / 백로그 / 추적성

| 문서 | 역할 |
|---|---|
| [`docs/requirements.md`](docs/requirements.md) | B/A 시리즈 31개 요구사항 + R-ID 부여 + DoD |
| [`docs/BACKLOG.md`](docs/BACKLOG.md) | 9개 스프린트 작업 분할, R-ID 역참조 |
| [`docs/traceability-matrix.md`](docs/traceability-matrix.md) | R-ID ↔ 산출물 ↔ 검증 ↔ 데모 캡처 |
| [`docs/adr/`](docs/adr/) | 아키텍처 의사결정 기록 (ADR-0001~) |
| [`docs/runbooks/`](docs/runbooks/) | 운영 시나리오·장애 대응 런북 |

---

## 6. 디렉터리 구조

```
.
├── CLAUDE.md                  # AI 에이전트 운영 규칙 (응답 전 항상 검토)
├── README.md                  # 본 문서
├── Makefile                   # bootstrap / demo-* 단축 명령
├── services/                  # 4개 마이크로서비스 (Spring Boot 3.5 / JDK 21)
│   ├── user-service/
│   ├── course-service/
│   ├── booking-service/       # Event Sourcing 대상
│   ├── notification-service/  # Kafka consumer
│   └── api-gateway/           # Spring Cloud Gateway 4.2
├── infra/
│   ├── k8s/                   # 매니페스트 (PDB, SA, NetworkPolicy 외)
│   ├── helm/                  # observability 등 차트 values
│   ├── kafka/                 # Strimzi 0.51 Kafka cluster + Topics
│   ├── istio/                 # 1.29.2 ambient
│   ├── argocd/                # ArgoCD 3.3 + Application 정의
│   └── rollouts/              # Argo Rollouts 1.9 Canary
├── observability/
│   ├── grafana/dashboards/    # RED 메트릭 4종
│   ├── alertmanager/
│   └── alerts/                # PrometheusRule (Kafka lag 등)
├── security/
│   ├── rbac/                  # dev / ops / sre ClusterRole
│   ├── netpol/                # default-deny + 화이트리스트
│   ├── gatekeeper/            # ConstraintTemplate + Constraint
│   ├── falco/                 # DaemonSet + falcosidekick
│   └── ir/                    # Incident Response 5단계 스크립트
├── chaos/                     # 장애 주입 스크립트 (Resilience4j 검증)
├── tests/postman/             # Postman/Newman E2E
├── scripts/                   # bootstrap, verify-*, check-versions
├── docs/
│   ├── requirements.md
│   ├── BACKLOG.md
│   ├── traceability-matrix.md
│   ├── adr/
│   ├── runbooks/
│   └── event-storming/
└── .github/workflows/         # CI / e2e / sonar / trivy / zap / deploy-*
```

---

## 7. 데모 캡처 (마일스톤별 갱신)

> 진행도에 따라 스크린샷·GIF를 본 섹션에 추가한다. 마일스톤 정의는 [`docs/BACKLOG.md`](docs/BACKLOG.md) 참고.

- [ ] **M1**: 4 서비스 + 비동기 이벤트 + 부분 응답 데모
- [ ] **M2**: CI 그린 + Grafana RED 대시보드
- [ ] **M3**: 보안 게이트(차단 PR vs 통과 PR) 비교
- [ ] **M4**: Canary 자동 롤백 영상 + Falco 이상 행위 탐지

---

## 8. 라이선스 / 기여

- License: MIT
- 본 리포지토리는 채용용 포트폴리오로 공개되어 있으며, 외부 기여는 받지 않습니다.

---

## 9. 면접 토킹 포인트 (요약)

- **MSA 분할 근거**: 이벤트 스토밍 결과 → bounded context 4개, 동기/비동기 채택 기준 ADR-0001 ([`docs/adr/0001-sync-vs-async.md`](docs/adr/))
- **장애 격리**: `course-service` 다운 시 booking이 `degraded:true` 부분 응답 (Resilience4j + 카오스 스크립트)
- **확장성**: KEDA가 `booking.created` lag 50 초과 시 replicas 1→5 (Sprint 8 데모)
- **DevSecOps 게이트**: SonarCloud 80% + Trivy + ZAP DAST + OPA Gatekeeper + Falco — 보안 사고 차단 PR vs 통과 PR 캡처 비교
- **Progressive Delivery**: Argo Rollouts 1.9의 Progress Threshold + AnalysisTemplate(5xx<1%) → 자동 롤백 영상
- **0원 운영**: 클라우드/유료 SaaS 의존 없음, 모든 데모를 로컬 16GB RAM에서 재현

# 백로그 (Sprint Plan)

`docs/requirements.md` 의 R-ID 31개를 9개 스프린트로 분할한 작업 목록.
각 작업은 R-ID에 역참조되며, 산출물 위치는 `docs/traceability-matrix.md` 와 동기화한다.

> **단계적 기동 원칙** — 16GB RAM 환경을 고려해 무거운 컴포넌트(Istio + Kafka + 관측 스택)는 단일 스프린트에 몰지 않고 분산 도입한다.

---

## Sprint 0 — 부트스트랩 (Day 1)

| Task | R-ID 매핑 | 산출물 |
|---|---|---|
| 리포 구조·문서 베이스 작성 (CLAUDE/requirements/BACKLOG/traceability/README) | (메타) | 본 PR |
| `Makefile` + `scripts/bootstrap.sh` (k3d 클러스터 생성, kubeconfig 합치기) | NFR-REPRO | `make bootstrap` 단일 명령 |
| `.editorconfig`, `.gitignore`, `.tool-versions` (asdf) | NFR-OS | 표준 도구 버전 고정 |

**예상 메모리**: < 100MB (k3d 미기동)

---

## Sprint 1 — 도메인 모델링 + 4 서비스 스켈레톤

| Task | R-ID | 산출물 |
|---|---|---|
| 이벤트 스토밍 보드 작성 | **B1.1.1** | `docs/event-storming/board.md` + Mermaid 다이어그램 |
| ADR-0001: 동기 vs 비동기 통신 기준 | **B1.1.2** | `docs/adr/0001-sync-vs-async.md` |
| Spring Boot 3.5 + JDK 21 멀티모듈 4개 서비스 스캐폴드 | (전제) | `services/{user,course,booking,notification}-service` |
| Dockerfile (distroless 베이스) + `docker-compose.local.yml` | (전제) | 로컬 빌드 가능 |

**예상 메모리**: 4 서비스 로컬 컨테이너 ≈ 1.5GB

---

## Sprint 2 — DB per Service + K8s 기본 매니페스트

| Task | R-ID | 산출물 |
|---|---|---|
| 서비스별 PostgreSQL StatefulSet 4개 (Bitnami chart) | **B1.1.3** | `infra/k8s/databases/` |
| ClusterIP + Headless Service + DNS 검증 스크립트 | **B1.2.1** | `scripts/verify-dns.sh` |
| ServiceAccount per service + automountServiceAccountToken false | **A1.3.2** | `infra/k8s/sa/` |

**예상 메모리**: PG ×4 + 4 services ≈ 2.5GB

---

## Sprint 3 — Kafka(Strimzi) + Event Sourcing + 비동기 통신

| Task | R-ID | 산출물 |
|---|---|---|
| Strimzi 0.51.0 Operator + Kafka cluster (KRaft, 3 broker) | **B1.1.4** | `infra/k8s/kafka/` |
| 토픽 정의: `booking.created`, `booking.confirmed`, `course.full` | **B1.1.4** | KafkaTopic CR |
| booking-service에 Event Sourcing 적용 (`booking_events` 테이블 + replay 엔드포인트) | **B1.1.5** | `BookingEvent.java`, replay 단위 테스트 |
| notification-service consumer + 멱등 처리 | **B1.1.4** | KafkaListener, idempotency 키 |

**예상 메모리**: + Kafka 3 broker ≈ +2GB → 누적 4.5GB

---

## Sprint 4 — Gateway + Resilience + Rate Limit

| Task | R-ID | 산출물 |
|---|---|---|
| Spring Cloud Gateway 4.2 + JWT 인증 필터 (RS256) | **B1.2.2** | `services/api-gateway/`, `keys/` |
| 부분 응답 시나리오 런북 작성 | **B1.2.3** | `docs/runbooks/partial-response.md` |
| Resilience4j 2.2 Circuit Breaker (booking → course) + Fallback | **B1.2.4** | `BookingService.java` `@CircuitBreaker(...fallbackMethod=)` |
| Gateway Rate Limiting (Redis token bucket) | **B1.2.5** | RouteFilter + Redis StatefulSet |
| Chaos: course-service kill → booking 부분 응답 검증 | **B1.2.4** | `chaos/scripts/kill-course-service.sh` |

**예상 메모리**: + Redis ≈ +200MB

---

## Sprint 5 — 테스트·CI 파이프라인 (단위 + E2E + 통합)

| Task | R-ID | 산출물 |
|---|---|---|
| JUnit 5 단위 테스트 + JaCoCo | **B1.3.1** | 서비스당 ≥ 30% 커버리지 |
| Testcontainers 통합 테스트 (PG + Kafka 실제 컨테이너) | **B1.3.4** | `*IT.java`, mock 0건 |
| Postman Collection (예약→이벤트→알림 시나리오) | **B1.3.2** | `tests/postman/bookflow.postman_collection.json` |
| Newman CI 워크플로 | **B1.3.5** | `.github/workflows/e2e.yaml` |
| `.github/workflows/ci.yaml` (matrix: 4 services) | **B1.3.1** | 단위/IT 자동 실행 |

**예상 메모리**: CI는 GitHub Actions 호스팅 러너에서 실행 → 로컬 무관

---

## Sprint 6 — 관측 스택 + Kafka Lag

| Task | R-ID | 산출물 |
|---|---|---|
| kube-prometheus-stack 84.5.0 설치 (Helm) | **B1.3.3** | `infra/helm/observability/` |
| ServiceMonitor 4개 + 게이트웨이 메트릭 | **B1.3.3** | `observability/servicemonitors/` |
| Grafana 대시보드 4종 (서비스별 RED 메트릭) | **B1.3.3** | `observability/grafana/dashboards/*.json` |
| Kafka Exporter (Prometheus) + Consumer lag PrometheusRule | **B1.3.6** | `observability/alerts/kafka-lag.yaml` |
| Slack 알림 라우팅 (Alertmanager) | A1.2.3 의 receiver 재사용 | `observability/alertmanager/config.yaml` |

**예상 메모리**: + 관측 스택 ≈ +1.5GB → 누적 6GB (한계 근접 → 단계적 기동 가이드 필요)

---

## Sprint 7 — DevSecOps 게이트 (SonarCloud + Trivy + Slack + ZAP + Gatekeeper)

| Task | R-ID | 산출물 |
|---|---|---|
| SonarCloud (퍼블릭 무료) 연동 + Quality Gate 80% | **A1.2.1** | `.github/workflows/sonar.yaml`, `sonar-project.properties` |
| Trivy GitHub Action (image + config 스캔) | **A1.2.2** | `.github/workflows/trivy.yaml` |
| Slack `#security-report` 웹훅 통합 | **A1.2.3** | Secret `SLACK_SECURITY_WEBHOOK_URL` |
| OWASP ZAP Full Scan + SARIF 업로드 | **A1.2.4** | `.github/workflows/zap.yaml` |
| OPA Gatekeeper 3.21 + ConstraintTemplate (`runAsNonRoot`, `readOnlyRootFilesystem`) | **A1.2.5** | `security/gatekeeper/` |

**예상 메모리**: + Gatekeeper ≈ +200MB

---

## Sprint 8 — 확장성: PDB + KEDA + ArgoCD Rollouts + 게이트웨이/메시 협업

| Task | R-ID | 산출물 |
|---|---|---|
| ADR-0002: Gateway + Service Mesh 책임 분리 | **A1.1.2** | `docs/adr/0002-gateway-mesh.md` |
| Istio 1.29.2 ambient mode 설치 (sidecar 대비 메모리 ↓) | **A1.1.2** | `infra/istio/` |
| 서비스별 PDB (`minAvailable: 2`) | **A1.1.3** | `infra/k8s/pdb/` |
| KEDA 2.19 + Kafka lag 기반 ScaledObject (booking-service) | **A1.1.4** | `infra/k8s/keda/booking-scaledobject.yaml` |
| ArgoCD 3.3 + Argo Rollouts 1.9 (Canary 25→50→100, AnalysisTemplate 5xx<1%) | **A1.1.5** | `infra/argocd/`, `infra/rollouts/` |
| 서비스별 독립 워크플로 + E2E 검증 | **A1.1.1** | `.github/workflows/deploy-{user,course,booking,notif}.yaml` |

**예상 메모리**: Istio ambient ≈ +500MB, ArgoCD ≈ +600MB → 단계적 기동 권장

---

## Sprint 9 — 보안 아키텍처: RBAC + NetworkPolicy + IR + Falco

| Task | R-ID | 산출물 |
|---|---|---|
| RBAC: dev / ops / sre ClusterRole + 검증 매트릭스 | **A1.3.1** | `security/rbac/`, `docs/runbooks/rbac-verify.md` |
| NetworkPolicy default-deny + 화이트리스트 + 검증 | **A1.3.3** | `security/netpol/`, `scripts/verify-netpol.sh` |
| Incident Response 5단계 자동화 스크립트 + 런북 | **A1.3.4** | `security/ir/{detect,isolate,analyze,recover,retro}.sh`, `docs/runbooks/ir.md` |
| Falco 0.43 DaemonSet (eBPF) + falcosidekick → Slack | **A1.3.5** | `security/falco/`, 이상행위 데모 캡처 |

**예상 메모리**: Falco DS ≈ +200MB

---

## 단계적 기동 매트릭스 (16GB RAM 보호)

| 시나리오 | 동시 기동 컴포넌트 | 예상 RAM |
|---|---|---|
| **로컬 개발 (lite)** | k3d + 4 services + PG ×4 | ~3GB |
| **이벤트 데모** | + Strimzi Kafka 3 broker | ~5GB |
| **관측 데모** | + kube-prometheus-stack | ~6.5GB |
| **풀스택 (드물게)** | + Istio ambient + ArgoCD + Gatekeeper + Falco | ~9–10GB |

> **풀스택은 면접 데모 직전에만 기동.** 일상 개발은 lite + 필요 컴포넌트만 활성화한다.

---

## 마일스톤 / 데모 체크포인트

- **M1 (Sprint 0–4 완료)**: 로컬 4 서비스 + 비동기 이벤트 + 부분 응답 데모
- **M2 (Sprint 5–6 완료)**: CI + 관측 대시보드 캡처, README에 GIF 첨부
- **M3 (Sprint 7 완료)**: 보안 게이트 통과 PR / 차단 PR 비교 캡처
- **M4 (Sprint 8–9 완료)**: 풀스택 캐너리 배포 + 자동 롤백 영상, RBAC/NetPol/Falco 데모

각 마일스톤 종료 시 README의 "데모 캡처" 섹션에 스크린샷·로그를 추가한다.

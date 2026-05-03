# 요구사항 명세서 (Requirements)

본 프로젝트는 **DevOps 포트폴리오** 목적의 MSA 데모이며, 아래의 **B(기본)·A(심화) 시리즈 모든 항목**(필수 + 선택)을 만족시킨다.
각 요구사항은 **R-ID**로 식별되며, `docs/BACKLOG.md` 의 작업과 `docs/traceability-matrix.md` 의 산출물에 역참조된다.

> R-ID 명명 규칙: `<프로젝트>-<섹션>-<순번>` (예: `B1.1.3`, `A1.2.4`)
> 본 프로젝트에서는 [선] 표시 여부와 무관하게 **모든 항목이 필수 구현 대상**이다.

---

## 0. 도메인 (서비스 컨텍스트)

- 서비스명: **BookFlow** — 온라인 클래스/코스 예약 플랫폼
- 마이크로서비스 4개:
  - `user-service` — 수강생 계정/JWT 발급
  - `course-service` — 코스 카탈로그/일정
  - `booking-service` — 수강 신청, **Event Sourcing 적용**
  - `notification-service` — 이메일/SMS mock
- 비즈니스 로직은 **데모용 mock 수준**으로 최소화한다 (CLAUDE.md B-1 우선순위 3).

---

## B. 기본 프로젝트 — MSA 구조 설계 및 구현 (16개)

### B-1. 마이크로서비스 분할 전략

| R-ID | 구분 | 요구사항 | DoD (Definition of Done) |
|---|---|---|---|
| B1.1.1 | 필수 | 도메인별 서비스 경계를 **이벤트 스토밍**으로 도출하고, 각 서비스가 독립 배포·확장·장애 격리 가능하도록 경계 정의 | `docs/event-storming/board.md` + 다이어그램, 4개 서비스 bounded context 정의 |
| B1.1.2 | 필수 | 서비스 간 통신 구조 (동기 REST vs 비동기 이벤트) 설계 + 적용 기준 문서화 | `docs/adr/0001-sync-vs-async.md` ADR, 시퀀스 다이어그램 2장 (동기/비동기) |
| B1.1.3 | 필수 | **Database per Service 패턴** 적용, 데이터 공유는 API 또는 이벤트만 허용 | 서비스별 PostgreSQL StatefulSet 4개, cross-DB 직접 접근 금지 NetworkPolicy로 강제 |
| B1.1.4 | [선] | **Kafka StatefulSet (Strimzi)** 배포 및 토픽 정의 (`booking.created`, `booking.confirmed`, `course.full`) | Strimzi 0.51.0 기반 KRaft 모드, 토픽 manifest, 서비스 간 이벤트 송수신 데모 |
| B1.1.5 | [선] | **Event Sourcing 패턴**을 `booking-service`에 적용, 변경 이력을 이벤트 저장소에 보관 | `BookingEvent` 테이블 + replay 엔드포인트, 단위 테스트로 상태 재구성 검증 |

### B-2. 서비스 디스커버리 및 로드 밸런싱

| R-ID | 구분 | 요구사항 | DoD |
|---|---|---|---|
| B1.2.1 | 필수 | Kubernetes ClusterIP + DNS로 서비스 디스커버리 구성 | 4개 서비스 ClusterIP, 내부 DNS(`<svc>.<ns>.svc.cluster.local`) 호출 검증 스크립트 |
| B1.2.2 | 필수 | API 게이트웨이 (Spring Cloud Gateway 또는 NGINX Ingress) 라우팅 + JWT 인증 필터 | 게이트웨이 라우트 6개, JWT 미보유 요청 401 반환 e2e 테스트 |
| B1.2.3 | 필수 | 서비스 장애 격리 시나리오 설계 문서 작성 (의존 서비스 다운 시 부분 응답) | `docs/runbooks/partial-response.md`, 시퀀스 다이어그램 + 응답 스키마 |
| B1.2.4 | [선] | **Resilience4j Circuit Breaker** + Fallback (course-service 장애 시 booking-service 부분 응답) | `chaos/scripts/kill-course-service.sh` 실행 시 booking-service 200 + `degraded:true` 반환 검증 |
| B1.2.5 | [선] | Spring Cloud Gateway **Rate Limiting** (서비스별 분당 요청 제한) | k6 부하 테스트로 429 응답 확인, Grafana 대시보드 패널 |

### B-3. 통합 테스트 및 운영 관리

| R-ID | 구분 | 요구사항 | DoD |
|---|---|---|---|
| B1.3.1 | 필수 | JUnit 5 단위 테스트 + CI 파이프라인 자동 실행 | 서비스당 ≥ 30% 커버리지 (CI 게이트는 A1.2.1에서 80%로 강화), `.github/workflows/ci.yaml` |
| B1.3.2 | 필수 | Postman Collection으로 E2E 시나리오 작성 (예약 → 확정 이벤트 → 알림) | `tests/postman/bookflow.postman_collection.json`, 로컬 Newman 실행 가능 |
| B1.3.3 | 필수 | Prometheus + Grafana로 에러율/응답 시간 수집 + 배포 후 Observability 확인 | kube-prometheus-stack 84.5.0, Grafana 대시보드 JSON 4개, ServiceMonitor 4개 |
| B1.3.4 | [선] | **Testcontainers** 로 실제 PostgreSQL/Kafka 컨테이너 통합 테스트 | mock 사용 0건, IT 테스트 클래스 ≥ 4개, CI에서 자동 실행 |
| B1.3.5 | [선] | **Newman CLI**로 Postman E2E를 CI에서 자동 실행 | `.github/workflows/e2e.yaml`, 실패 시 PR 머지 차단 |
| B1.3.6 | [선] | **Kafka Exporter** 로 consumer lag 수집 + 임계치 알림 | PrometheusRule, lag > 100 시 Slack 경보 |

---

## A. 심화 프로젝트 — 확장성 + 보안 강화 (15개)

### A-1. 마이크로서비스 확장성 설계

| R-ID | 구분 | 요구사항 | DoD |
|---|---|---|---|
| A1.1.1 | 필수 | 서비스별 **독립 배포 파이프라인** 분리, 한 서비스 배포가 타 서비스에 영향 없음을 E2E 검증 | 서비스별 워크플로 4개, 의존 서비스 미배포 상태에서 단일 서비스 deploy 시 e2e 통과 |
| A1.1.2 | 필수 | API 게이트웨이 + 서비스 메시 협업 구조 검토 후 채택, ADR 작성 | `docs/adr/0002-gateway-mesh.md` (Istio + Spring Cloud Gateway 책임 분리) |
| A1.1.3 | 필수 | **PodDisruptionBudget(PDB)** 으로 최소 Pod 수 2개 보장 | 서비스당 PDB manifest, `kubectl drain` 시뮬레이션에서 무중단 검증 |
| A1.1.4 | [선] | **KEDA** (Kafka consumer lag 기반) 자동 확장 ScaledObject 구성 | booking-service 부하 주입 시 lag > 50으로 replicas 1→5 스케일아웃 데모 |
| A1.1.5 | [선] | **ArgoCD Rollouts Canary 배포** (단계별 에러율 확인 + 자동 롤백) | Rollout YAML, Prometheus AnalysisTemplate, 의도적 5xx 주입 시 자동 롤백 캡처 |

### A-2. DevSecOps 파이프라인 강화

| R-ID | 구분 | 요구사항 | DoD |
|---|---|---|---|
| A1.2.1 | 필수 | CI에 **SonarQube/SonarCloud** 정적 분석 통합. 커버리지 < 80% 또는 Critical 이슈 발견 시 파이프라인 중단 + PR 코멘트 자동 게시 | Quality Gate `bookflow-strict`, `.github/workflows/sonar.yaml`, 실패 PR 데모 캡처 |
| A1.2.2 | 필수 | **Trivy** Kubernetes manifest 스캔 (`trivy config`) 으로 privileged·root 실행 사전 차단 | `.github/workflows/trivy.yaml`, HIGH 이상 1건이라도 발견 시 fail |
| A1.2.3 | 필수 | 보안 스캔 결과를 **Slack `#security-report`** 채널 연동 | Incoming Webhook URL을 GitHub Secrets로 관리, 실패 시 Slack 메시지 캡처 |
| A1.2.4 | [선] | **OWASP ZAP** staging 배포 후 DAST 수행 + GitHub Security 탭에 SARIF 업로드 | ZAP Full Scan Action + `github/codeql-action/upload-sarif`, Security 탭 캡처 |
| A1.2.5 | [선] | **OPA Gatekeeper** ConstraintTemplate 으로 `runAsNonRoot:true`·`readOnlyRootFilesystem:true` 를 **`bookflow` Namespace 전체에 강제**, 위반 배포 거부 검증 | ConstraintTemplate + Constraint(`match.namespaces=[bookflow]`), 위반 Deployment apply 시 admission denied 로그 |

### A-3. 보안 아키텍처 재설계

| R-ID | 구분 | 요구사항 | DoD |
|---|---|---|---|
| A1.3.1 | 필수 | Kubernetes RBAC: 개발자(조회 전용) / 운영자(Deployment 수정) / SRE(Namespace 전체) 역할 분리 | ClusterRole 3개 + RoleBinding, `kubectl auth can-i` 검증 매트릭스 |
| A1.3.2 | 필수 | 서비스별 ServiceAccount 분리 + 최소 권한 (ClusterRole 대신 Role + RoleBinding) | 서비스당 SA 1개, namespace-scoped Role만 사용, `auto-mount: false` 적용 |
| A1.3.3 | 필수 | **NetworkPolicy** 로 서비스 간 접근 제어, 의도하지 않은 통신 차단 검증 | default-deny + 화이트리스트 정책, `kubectl exec` 통신 테스트 매트릭스 |
| A1.3.4 | [선] | 보안 사고 대응(Incident Response) 5단계 정의 + 자동화 스크립트 (탐지→격리→분석→복구→회고) | `security/ir/{detect,isolate,analyze,recover,retro}.sh`, IR 런북 |
| A1.3.5 | [선] | **Falco** DaemonSet 배포 + 컨테이너 런타임 이상 행위 탐지 + Slack 연동 | falcosidekick + Webhook, `kubectl exec ... bash` 테스트 시 Slack 알림 캡처 |

---

## 합계

- **B 시리즈 (기본)**: 필수 9 + [선] 7 = **16개**
- **A 시리즈 (심화)**: 필수 9 + [선] 6 = **15개**
- **R-ID 총합**: **31개**
- 본 프로젝트는 [선] 포함 **31개 전부**를 필수 구현 대상으로 추적한다.

> 항목 수 31개는 사용자 확인 완료 (2026-05-03). 본 매트릭스가 단일 진실의 원천(Single Source of Truth)이다.

---

## 비기능 요구사항 (NFR, 공통 게이트)

| NFR-ID | 항목 | 기준 |
|---|---|---|
| NFR-COST | 비용 | 전체 구축·운영 비용 0원 (무료 티어/오픈소스만 사용) |
| NFR-RAM | 리소스 | 16GB RAM 호스트에서 실행 가능. 풀스택 동시 기동 시 OOM 없음 |
| NFR-OS | 환경 | Ubuntu 24.04 (WSL2 가능) 기준 명령어로 동작 |
| NFR-VER | 버전 | 모든 도구는 2026-05 기준 stable. 베타/RC 사용 금지 |
| NFR-DOC | 문서화 | 모든 R-ID는 README + 다이어그램 + 스크린샷·로그로 입증 |
| NFR-REPRO | 재현성 | `make bootstrap` 한 번으로 로컬 풀스택 기동 |

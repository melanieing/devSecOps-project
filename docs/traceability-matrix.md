# 추적성 매트릭스 (Traceability Matrix)

`docs/requirements.md` 의 **R-ID 31개**가 어떤 산출물·테스트·검증 절차로 입증되는지 역참조하는 표.
PR 머지 전 본 매트릭스의 모든 행이 채워졌는지 확인한다 (NFR-DOC).

> 상태 표기: ⬜ 미시작 / 🟨 진행중 / ✅ 완료 / ⬛ N/A
> 본 프로젝트 출범 시점 — 모든 행은 ⬜ 상태로 시작한다.

---

## B 시리즈 (16)

| R-ID | 핵심 도구·버전 | 산출물 위치 | 검증 방법 | 데모 캡처 | 상태 |
|---|---|---|---|---|---|
| B1.1.1 | (다이어그램) | `docs/event-storming/board.md` | 4 bounded context, 외부 이벤트 ≥ 6개 | Mermaid 캡처 | ⬜ |
| B1.1.2 | (ADR) | `docs/adr/0001-sync-vs-async.md` | 동기/비동기 적용 기준 표 + 시퀀스 다이어그램 | PR 링크 | ⬜ |
| B1.1.3 | PostgreSQL 16 (StatefulSet) | `infra/k8s/databases/` | `kubectl exec` 로 cross-DB 접근 시도 → NetworkPolicy 차단 | 로그 캡처 | ⬜ |
| B1.1.4 | Strimzi 0.51.0 + Kafka KRaft | `infra/k8s/kafka/`, `KafkaTopic/*.yaml` | `kafka-console-consumer` 로 토픽별 메시지 수신 | 콘솔 캡처 | ⬜ |
| B1.1.5 | Spring Data JPA + 자체 이벤트 테이블 | `services/booking-service/src/.../BookingEvent.java` | replay 단위 테스트로 동일 상태 재구성 검증 | JUnit 리포트 | ⬜ |
| B1.2.1 | K8s 1.35 ClusterIP / CoreDNS | `infra/k8s/services/`, `scripts/verify-dns.sh` | `nslookup <svc>.<ns>.svc.cluster.local` 통과 | 스크립트 출력 | ⬜ |
| B1.2.2 | Spring Cloud Gateway 4.2 | `services/api-gateway/` | JWT 미보유 요청 401, 보유 요청 200 | E2E 결과 | ⬜ |
| B1.2.3 | (런북) | `docs/runbooks/partial-response.md` | 시퀀스 + 응답 스키마 정의 | 문서 | ⬜ |
| B1.2.4 | Resilience4j 2.2 | `BookingServiceImpl#bookCourse` `@CircuitBreaker` | `chaos/scripts/kill-course-service.sh` 실행 시 `degraded:true` 반환 | curl 결과 | ⬜ |
| B1.2.5 | Spring Cloud Gateway + Redis | `gateway/RouteFilters.java` | k6 부하: 분당 60 초과 시 429 | k6 리포트 | ⬜ |
| B1.3.1 | JUnit 5 + JaCoCo | `services/*/src/test/`, `.github/workflows/ci.yaml` | CI에서 자동 실행, 리포트 아티팩트 업로드 | Actions 링크 | ⬜ |
| B1.3.2 | Postman / Newman | `tests/postman/bookflow.postman_collection.json` | 로컬 `newman run` 모든 시나리오 통과 | 로그 | ⬜ |
| B1.3.3 | kube-prometheus-stack 84.5.0 | `infra/helm/observability/`, `observability/grafana/dashboards/*.json` | RED 메트릭 4 패널 표시 | Grafana 캡처 | ⬜ |
| B1.3.4 | Testcontainers 1.20 | `services/*/src/test/.../*IT.java` | mock 0건, IT ≥ 4개 통과 | CI 리포트 | ⬜ |
| B1.3.5 | Newman CLI | `.github/workflows/e2e.yaml` | PR에서 실패 시 머지 차단 | Action 캡처 | ⬜ |
| B1.3.6 | Kafka Exporter + PrometheusRule | `observability/alerts/kafka-lag.yaml` | lag 인위 주입 → Slack 알림 | Slack 캡처 | ⬜ |

---

## A 시리즈 (15)

| R-ID | 핵심 도구·버전 | 산출물 위치 | 검증 방법 | 데모 캡처 | 상태 |
|---|---|---|---|---|---|
| A1.1.1 | GitHub Actions matrix | `.github/workflows/deploy-*.yaml` | 한 서비스 배포 후 다른 서비스 스킵, e2e 통과 | Action 로그 | ⬜ |
| A1.1.2 | Istio 1.29.2 ambient + Spring Cloud Gateway | `docs/adr/0002-gateway-mesh.md`, `infra/istio/` | ADR + 네트워크 흐름도 | 다이어그램 | ⬜ |
| A1.1.3 | K8s PDB | `infra/k8s/pdb/*.yaml` | `kubectl drain` 시 minAvailable=2 유지 | drain 로그 | ⬜ |
| A1.1.4 | KEDA 2.19.0 | `infra/k8s/keda/booking-scaledobject.yaml` | 부하 주입 → replicas 1→5, 부하 종료 → 1 회귀 | HPA·KEDA 로그 | ⬜ |
| A1.1.5 | Argo Rollouts 1.9 GA | `infra/rollouts/booking-rollout.yaml` | 5xx 인위 주입 시 자동 롤백 | Rollout dashboard | ⬜ |
| A1.2.1 | SonarCloud (퍼블릭 무료) | `.github/workflows/sonar.yaml`, `sonar-project.properties` | 커버리지 < 80% PR 자동 차단 | PR 코멘트 | ⬜ |
| A1.2.2 | Trivy 0.70.0 | `.github/workflows/trivy.yaml` | privileged 컨테이너 매니페스트 의도적 추가 시 fail | Action 로그 | ⬜ |
| A1.2.3 | Slack Incoming Webhook | GitHub Secrets `SLACK_SECURITY_WEBHOOK_URL` | Trivy/ZAP 실패 시 Slack 메시지 | Slack 캡처 | ⬜ |
| A1.2.4 | OWASP ZAP 2.17.0 + SARIF | `.github/workflows/zap.yaml` | GitHub Security 탭에 결과 노출 | Security 탭 캡처 | ⬜ |
| A1.2.5 | OPA Gatekeeper 3.21 | `security/gatekeeper/` | 위반 Deployment apply → admission denied | kubectl 로그 | ⬜ |
| A1.3.1 | K8s RBAC | `security/rbac/` | `kubectl auth can-i` 매트릭스 표 | 표 + 캡처 | ⬜ |
| A1.3.2 | ServiceAccount + Role | `infra/k8s/sa/`, `security/rbac/roles/` | 서비스 SA로만 토큰 마운트, ClusterRole 미사용 | YAML diff | ⬜ |
| A1.3.3 | NetworkPolicy | `security/netpol/` | 화이트리스트 외 통신 차단 매트릭스 | 스크립트 출력 | ⬜ |
| A1.3.4 | (스크립트 + 런북) | `security/ir/{detect,isolate,analyze,recover,retro}.sh` | 5단계 시나리오 dry-run | 런북 + 로그 | ⬜ |
| A1.3.5 | Falco 0.43.0 + falcosidekick | `security/falco/` | `kubectl exec ... bash` → Slack 알림 | Slack 캡처 | ⬜ |

---

## NFR 점검 (PR 머지 시 필수)

| NFR | 점검 방법 | 상태 |
|---|---|---|
| NFR-COST | 가이드 내 유료 서비스 사용 0건 | ⬜ |
| NFR-RAM | `make demo-fullstack` 실행 시 호스트 가용 RAM 모니터 | ⬜ |
| NFR-OS | Ubuntu 24.04 cleanroom 검증 | ⬜ |
| NFR-VER | `scripts/check-versions.sh` 통과 | ⬜ |
| NFR-DOC | 본 매트릭스의 모든 R-ID 행이 ✅ | ⬜ |
| NFR-REPRO | `make bootstrap` 단일 명령 성공 | ⬜ |

---

## 갱신 규칙

1. PR이 R-ID와 매핑되는 산출물을 추가/수정한 경우, 반드시 본 매트릭스의 해당 행 상태를 갱신한다.
2. 새 R-ID가 추가되면 `requirements.md` → `BACKLOG.md` → 본 매트릭스 순으로 동기화한다.
3. CLAUDE.md C 섹션 자가 점검 체크리스트의 마지막 항목이 본 매트릭스 점검을 강제한다.

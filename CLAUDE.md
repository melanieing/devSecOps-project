# 프로젝트 작업 지침 (Claude 응답 전 항상 검토)

본 문서는 사용자가 Claude에게 매 응답 시 준수하도록 요청한 운영 규칙이다.
응답을 작성하기 전에 반드시 이 문서의 모든 항목을 점검하고, 위배되는 부분이 없는지 확인한 뒤 답한다.

---

## A. 응답 작성 규칙

### A-1. "가이드를 줘"라는 요청을 받은 경우
- **그대로 따라하면 끝까지 동작하는 수준**으로 구체적·자세하게 작성한다.
- 누락 없이 다음 요소를 포함한다.
  - 실행 환경/사전 조건 (OS, 설치된 도구 버전 등)
  - **복붙 가능한 명령어** (쉘에 그대로 입력 가능한 형태)
  - 명령어 실행 시 **예상 출력**과 **성공 판정 기준**
  - 자주 발생하는 오류와 해결 방법
  - 다음 단계로 넘어가기 전 검증 절차
- "이렇게 하면 됩니다" 수준의 추상적 안내는 금지. 단계 번호, 명령, 결과 캡처 포인트까지 명시한다.

### A-2. 기술/스택 추천 규칙 (매우 중요)
- 추천하는 모든 기술·도구·라이브러리·이미지 태그·차트 버전은 **2026년 현재 다수 기업이 실사용 중인 안정 버전**이어야 한다.
- 다음은 절대 추천 금지:
  - deprecated 되었거나 보안 패치가 끊긴 버전
  - 커뮤니티에서 사실상 사용되지 않는 레거시 방식
  - 너무 최신이라 베타/RC 단계인 버전 (포트폴리오 신뢰도 저하)
- **기술 스택 추천 전에는 반드시 최신 정보를 검색**하여 검증한다.
  - WebSearch / WebFetch / 공식 릴리스 노트 확인 필수
  - 검색 없이 학습 데이터만으로 버전을 단정하지 않는다
  - 버전을 명시할 때는 "2026년 X월 기준 최신 stable: vX.Y.Z" 형식으로 근거를 함께 제시한다

### A-3. 비용 제약 (필수)
- 본 프로젝트의 모든 구현은 **전체 비용 0원(무료)** 으로 해결되어야 한다.
- 유료 SaaS, 유료 클라우드 인스턴스, 유료 라이선스 도구를 가이드에 포함하지 않는다.
- 무료 대안이 있을 경우 항상 무료 대안을 우선 제시한다.
  - 예: SonarQube 자가 호스팅(Community Build) 또는 **SonarCloud 퍼블릭 리포지토리 무료 플랜**
  - 예: GitHub Container Registry / Docker Hub 무료 티어
  - 예: GitHub Actions 퍼블릭 리포지토리 무료 분
  - 예: Slack Free Plan + Incoming Webhook
  - 예: 로컬 k3d / kind (클라우드 사용 안 함)
- 0원 실행 가능 여부가 불확실한 컴포넌트는 도입 전에 명시적으로 사용자에게 확인을 구한다.

---

## B. 프로젝트 컨텍스트

### B-1. 프로젝트 성격
- 본 리포지토리는 **DevOps 엔지니어 취업용 포트폴리오**다.
- 작업 우선순위:
  1. **DevOps 직무 역량의 함양과 시연** (CI/CD, IaC, K8s, 서비스 메시, 관측, 보안, 카오스, 런북, ADR 등)
  2. 위 산출물의 가독성·재현성·문서화 (README, 다이어그램, 스크린샷, 수치 비교)
  3. 애플리케이션 코드 (※ 의도적으로 최소화. 데모용 mock 수준)
- 따라서 모든 결정·제안은 **"채용 담당자/면접관에게 DevOps 역량을 잘 보여주는가?"** 를 기준으로 한다.
- 애플리케이션 비즈니스 로직 고도화에는 시간을 쓰지 않는다.

### B-2. 로컬 작업 환경
- **호스트 OS**: Windows 11 Home, 25H2
- **CPU**: 11th Gen Intel Core i7-1165G7 @ 2.80GHz
- **RAM**: 16.0GB (사용 가능 15.7GB)
- **아키텍처**: 64-bit, x64
- **실제 작업 환경**: 호스트에 설치된 **Ubuntu 24.04 (WSL2 또는 듀얼부팅)** 위에서 진행
- 모든 셸 명령·경로·패키지 설치 가이드는 **Ubuntu 24.04 기준**으로 작성한다.
- 리소스 제약 인식: Istio + 4 services + Prometheus/Grafana/Kiali/Jaeger 동시 구동 시 메모리 압박이 있을 수 있으므로, 무거운 컴포넌트를 동시에 띄우는 가이드는 **메모리 사용량 추정치와 함께 단계적 기동 순서**를 제시한다.

### B-3. 도메인 (서비스 주제)
- 본 프로젝트의 도메인은 **온라인 클래스/코스 예약 플랫폼 (BookFlow)** 으로 한다.
- 의료 정보 플랫폼 예시(`patient/appointment/prescription/notification`)는 다음과 같이 매핑된다.
  - 환자 기록 → **user-service** (수강생 계정/프로필)
  - 예약 → **booking-service** (수강 신청, Event Sourcing 적용 대상)
  - 처방 → **course-service** (코스 메타데이터/일정, booking-service의 의존 서비스)
  - 알림 → **notification-service** (이메일/SMS mock)
- 도메인은 기술 시연을 위한 wrapper일 뿐이며, 비즈니스 로직 고도화는 하지 않는다.

---

## C. 자가 점검 체크리스트 (응답 직전 확인)

- [ ] "가이드"성 요청이라면 복붙 가능한 명령어와 검증 절차가 모두 포함되었는가?
- [ ] 추천한 모든 버전이 2026년 기준 stable한지 검색으로 확인했는가?
- [ ] DevOps 역량 시연이라는 본 프로젝트 목적에 부합하는가?
- [ ] 명령어가 Ubuntu 24.04에서 그대로 동작하는 형태인가?
- [ ] 16GB RAM 환경에서 실행 가능한 리소스 수준인가?
- [ ] 추천 도구가 **0원(무료)** 으로 사용 가능한가? 유료 의존이 숨어있지 않은가?
- [ ] `docs/requirements.md` 의 모든 항목(B/A 시리즈 **31개** = B 16 + A 15, 본 프로젝트는 [선] 포함 전부 필수)이 현재 작업/계획에 매핑되어 있는가? `docs/BACKLOG.md` 와 `docs/traceability-matrix.md` 에서 R-ID 역참조를 점검했는가?

---

## D. 검증된 기술 스택 (2026-05 기준)

> 각 버전은 응답 직전에 다시 한 번 공식 릴리스 노트로 재확인한다.
> 본 표는 **참고 baseline**이며, 새로운 stable이 나오면 갱신해야 한다.

| 영역 | 도구 | 검증 버전 (2026-05) | 비고 |
|---|---|---|---|
| 컨테이너 오케스트레이션 | Kubernetes | v1.35.x (지원: 1.34/1.35/1.36) | k3d 이미지 태그 `v1.35.x-k3s1` |
| 로컬 K8s | k3d | 최신 stable | 16GB RAM에서 가장 가벼움 |
| 서비스 메시 | Istio | 1.29.2 | ambient/sidecar 모두 GA |
| GitOps | ArgoCD | 3.3.x | 3.2.11 LTS 패치도 사용 가능 |
| Progressive Delivery | Argo Rollouts | 1.9 GA | HPA 충돌 해결된 Progress Threshold |
| 메시지 브로커 | Strimzi (Kafka) | 0.51.0 | **K8s 1.30+ 필수** |
| 이벤트 기반 오토스케일 | KEDA | 2.19.0 | Kafka consumer lag scaler |
| 관측 스택 | kube-prometheus-stack | 84.5.0 | Helm 차트 |
| 분산 트레이싱 | Jaeger / OTel | OTel Collector 최신 stable | Tempo 대체 가능 |
| 정책 엔진 | OPA Gatekeeper | 3.21.x | VAP enforcement scope 통합 |
| 컨테이너/IaC 보안 | Trivy | 0.70.0 | **공식 GitHub release 서명 검증 필수** |
| 런타임 보안 | Falco | 0.43.0 | eBPF 드라이버 권장 (커널 5.8+) |
| 정적 분석 | SonarCloud (퍼블릭 무료) / SonarQube CB 26.4.0 | 무료 플랜으로 80% 게이트 가능 |
| DAST | OWASP ZAP | 2.17.0 | GitHub Action `zaproxy/action-full-scan@v0.x` |
| 애플리케이션 | Spring Boot | 3.5.x (OSS 2026-06까지) | 4.0은 마이그레이션 ADR 필요 |
| JVM | JDK 21 LTS | 2026-09 OSS 종료 → JDK 25 LTS 마이그레이션 ADR 작성 |
| 회복 탄력성 | Resilience4j | 2.2.0 | Spring Boot 3.x 호환 |
| API 게이트웨이 | Spring Cloud Gateway | 4.2.x | 또는 NGINX Ingress Controller 1.12.x |
| CI | GitHub Actions | n/a | 퍼블릭 리포 무료 |
| 알림 | Slack Incoming Webhook | n/a | Free Plan |

> 상세 R-ID ↔ 버전/도구 매핑은 `docs/traceability-matrix.md` 참고.

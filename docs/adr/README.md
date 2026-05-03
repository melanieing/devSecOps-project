# Architecture Decision Records (ADR)

본 디렉터리는 BookFlow 프로젝트의 주요 아키텍처 의사결정을 **MADR-lite** 포맷으로 보관한다.
의사결정 변경 시 기존 ADR을 수정하지 않고 새 번호로 추가한 뒤 `Status: Superseded by ADR-NNNN` 으로 갱신한다.

## 인덱스

| 번호 | 제목 | 상태 | 관련 R-ID |
|---|---|---|---|
| 0001 | 동기 REST vs 비동기 이벤트 통신 기준 | Proposed | B1.1.2 |
| 0002 | API Gateway + Service Mesh 책임 분리 | Proposed | A1.1.2 |

## 템플릿

```markdown
# ADR-NNNN: <결정 제목>

- **Status**: Proposed | Accepted | Deprecated | Superseded by ADR-MMMM
- **Date**: YYYY-MM-DD
- **R-ID**: B1.x.y / A1.x.y
- **Decision drivers**: 비용·성능·운영 복잡도·보안 등

## Context
무엇을, 왜 결정해야 하는가?

## Considered options
- 옵션 A
- 옵션 B

## Decision
선택한 옵션과 근거.

## Consequences
- (+) 긍정적 영향
- (-) 부정적 영향 / trade-off
- (!) 후속 조치 필요 항목
```

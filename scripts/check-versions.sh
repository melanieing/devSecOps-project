#!/usr/bin/env bash
#
# scripts/check-versions.sh
# NFR-VER 게이트: 호스트에 설치된 도구가 2026-05 기준 stable 인지 확인.
# 본 스크립트는 단순 안내성이며, 누락된 도구는 안내만 출력하고 0으로 종료한다.
# (CI 환경이 아닌 로컬 부트스트랩에서도 사용되기 때문)

set -u
GREEN=$'\033[0;32m'; YELLOW=$'\033[1;33m'; RED=$'\033[0;31m'; NC=$'\033[0m'

declare -A TARGET=(
  [docker]="27."
  [kubectl]="1.35"
  [helm]="v3.16"
  [k3d]="v5."
  [java]="21."
  [mvn]="3.9"
)

check() {
  local cmd="$1" expected="$2" current
  if ! command -v "$cmd" >/dev/null 2>&1; then
    printf "${YELLOW}[WARN]${NC} %-8s 미설치 — Quick Start §4.1 참고\n" "$cmd"
    return
  fi
  case "$cmd" in
    docker)  current="$(docker version --format '{{.Client.Version}}' 2>/dev/null)" ;;
    kubectl) current="$(kubectl version --client=true -o json 2>/dev/null | sed -n 's/.*"gitVersion": *"v\([0-9.]*\).*/\1/p' | head -1)" ;;
    helm)    current="$(helm version --short 2>/dev/null)" ;;
    k3d)     current="$(k3d version 2>/dev/null | head -1 | awk '{print $3}')" ;;
    java)    current="$(java -version 2>&1 | head -1 | sed -n 's/.*"\([0-9]*\).*/\1/p')" ;;
    mvn)     current="$(mvn -v 2>/dev/null | head -1 | awk '{print $3}')" ;;
  esac
  if [[ "$current" == *"$expected"* ]]; then
    printf "${GREEN}[ OK ]${NC} %-8s %s\n" "$cmd" "$current"
  else
    printf "${YELLOW}[WARN]${NC} %-8s 현재: %s / 권장: %s* — CLAUDE.md A-2 규칙으로 재검증 필요\n" "$cmd" "$current" "$expected"
  fi
}

echo "── NFR-VER (2026-05 stable) ──────────────────────────"
for c in "${!TARGET[@]}"; do check "$c" "${TARGET[$c]}"; done
echo "──────────────────────────────────────────────────────"
echo "버전 갱신 시: README §3 표 + CLAUDE.md D 표를 함께 갱신할 것."
exit 0

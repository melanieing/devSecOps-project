#!/usr/bin/env bash
#
# scripts/bootstrap.sh
# Sprint 0 산출물: k3d 클러스터 + 네임스페이스 + 기본 라벨/SA 생성.
# 호출: make bootstrap (CLUSTER, NAMESPACE, K3S_VERSION 환경변수 사용 가능)

set -euo pipefail

CLUSTER="${1:-bookflow}"
NAMESPACE="${2:-bookflow}"
K3S_VERSION="${3:-v1.35.2-k3s1}"

echo "[bootstrap] cluster=${CLUSTER}, namespace=${NAMESPACE}, k3s=${K3S_VERSION}"

if k3d cluster list -o json 2>/dev/null | grep -q "\"name\": \"${CLUSTER}\""; then
  echo "[bootstrap] k3d 클러스터 '${CLUSTER}' 가 이미 존재합니다. 재사용."
else
  k3d cluster create "${CLUSTER}" \
    --image "rancher/k3s:${K3S_VERSION}" \
    --servers 1 --agents 2 \
    --port "8080:80@loadbalancer" \
    --port "8443:443@loadbalancer" \
    --k3s-arg "--disable=traefik@server:0" \
    --wait
fi

kubectl create namespace "${NAMESPACE}" --dry-run=client -o yaml | kubectl apply -f -
kubectl label namespace "${NAMESPACE}" \
  app.kubernetes.io/part-of=bookflow \
  pod-security.kubernetes.io/enforce=restricted \
  pod-security.kubernetes.io/warn=restricted \
  --overwrite

echo "[bootstrap] 완료. 'kubectl get ns ${NAMESPACE}' 로 확인."

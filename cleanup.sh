#!/usr/bin/env bash
set -euo pipefail

IMAGE_NAME="tb-minio:minio"
CONTAINER_NAME="minio"

echo "===> 刪除容器"
podman rm -f "${CONTAINER_NAME}" >/dev/null 2>&1 || true

if [[ "${1:-}" == "--image" ]]; then
  echo "===> 刪除 image"
  podman rmi -f "${IMAGE_NAME}" >/dev/null 2>&1 || true
fi

echo "===> 完成"
echo "資料目錄未刪除"

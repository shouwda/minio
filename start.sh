#!/usr/bin/env bash
set -euo pipefail

CONTAINER_NAME="minio"

echo "===> 啟動容器"
podman start "${CONTAINER_NAME}"
echo "===> 已啟動 ${CONTAINER_NAME}"

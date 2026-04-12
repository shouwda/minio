#!/usr/bin/env bash
set -euo pipefail

CONTAINER_NAME="minio"

echo "===> 停止容器"
podman stop "${CONTAINER_NAME}"
echo "===> 已停止 ${CONTAINER_NAME}"

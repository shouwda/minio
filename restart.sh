#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$HOME/workspace/minio"
DATA_DIR="$HOME/workspace/minio/data"
IMAGE_NAME="tb-minio:minio"
CONTAINER_NAME="minio"
RELEASE="local"
ARCH="arm64"

MINIO_ROOT_USER="minioshouwda"
MINIO_ROOT_PASSWORD="minioshouwda"

cd "$REPO_DIR"

echo "===> 重新編譯 Linux/${ARCH} MinIO binary"
GOOS=linux GOARCH="${ARCH}" go build -o "minio-${ARCH}.${RELEASE}"

echo "===> 更新附檔"
shasum -a 256 "minio-${ARCH}.${RELEASE}" > "minio-${ARCH}.${RELEASE}.sha256sum"
touch "minio-${ARCH}.${RELEASE}.minisig"

echo "===> 重建 image"
podman rmi -f "${IMAGE_NAME}" >/dev/null 2>&1 || true
podman build \
  --platform "linux/${ARCH}" \
  --build-arg TARGETARCH="${ARCH}" \
  --build-arg RELEASE="${RELEASE}" \
  -t "${IMAGE_NAME}" .

echo "===> 重建容器"
podman rm -f "${CONTAINER_NAME}" >/dev/null 2>&1 || true

mkdir -p "$DATA_DIR"

podman run -d \
  --name "${CONTAINER_NAME}" \
  -p 9000:9000 \
  -p 9001:9001 \
  -v "${DATA_DIR}:/data:Z" \
  -e MINIO_ROOT_USER="${MINIO_ROOT_USER}" \
  -e MINIO_ROOT_PASSWORD="${MINIO_ROOT_PASSWORD}" \
  "${IMAGE_NAME}" server /data --console-address ":9001"

echo
echo "===> 重啟完成"
echo "API:     http://127.0.0.1:9000"
echo "Console: http://127.0.0.1:9001"
echo
echo "podman ps"
echo "podman logs -f ${CONTAINER_NAME}"

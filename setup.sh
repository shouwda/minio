#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/minio/minio.git"
REPO_DIR="$HOME/workspace/minio/minio"
DATA_DIR="$HOME/workspace/minio/data"
IMAGE_NAME="tb-minio:minio"
CONTAINER_NAME="minio"
RELEASE="local"
ARCH="arm64"

MINIO_ROOT_USER="minioshouwda"
MINIO_ROOT_PASSWORD="minioshouwda"

echo "===> 檢查 Go"
if ! command -v go >/dev/null 2>&1; then
  echo "找不到 go，請先安裝 Go"
  exit 1
fi
go version

echo "===> 檢查 Podman"
if ! command -v podman >/dev/null 2>&1; then
  echo "找不到 podman，請先安裝 Podman"
  exit 1
fi

echo "===> 啟動 Podman machine"
if ! podman machine list --format '{{.Name}}' 2>/dev/null | grep -q .; then
  podman machine init
fi
podman machine start 2>/dev/null || true
podman info >/dev/null

echo "===> 準備目錄"
mkdir -p "$HOME/workspace/minio"
mkdir -p "$DATA_DIR"

echo "===> 取得 MinIO 原始碼"
if [ ! -d "$REPO_DIR/.git" ]; then
  git clone "$REPO_URL" "$REPO_DIR"
else
  echo "MinIO repo 已存在，跳過 clone"
fi

cd "$REPO_DIR"

echo "===> 編譯 Linux/${ARCH} MinIO binary"
GOOS=linux GOARCH="${ARCH}" go build -o "minio-${ARCH}.${RELEASE}"

echo "===> 產生 Dockerfile 需要的附檔"
shasum -a 256 "minio-${ARCH}.${RELEASE}" > "minio-${ARCH}.${RELEASE}.sha256sum"
touch "minio-${ARCH}.${RELEASE}.minisig"

echo "===> 建立 Podman image"
podman build \
  --platform "linux/${ARCH}" \
  --build-arg TARGETARCH="${ARCH}" \
  --build-arg RELEASE="${RELEASE}" \
  -t "${IMAGE_NAME}" .

echo "===> 刪除舊容器（若存在）"
podman rm -f "${CONTAINER_NAME}" >/dev/null 2>&1 || true

echo "===> 啟動 MinIO 容器"
podman run -d \
  --name "${CONTAINER_NAME}" \
  -p 9000:9000 \
  -p 9001:9001 \
  -v "${DATA_DIR}:/data:Z" \
  -e MINIO_ROOT_USER="${MINIO_ROOT_USER}" \
  -e MINIO_ROOT_PASSWORD="${MINIO_ROOT_PASSWORD}" \
  "${IMAGE_NAME}" server /data --console-address ":9001"

echo
echo "===> 啟動完成"
echo "API:     http://127.0.0.1:9000"
echo "Console: http://127.0.0.1:9001"
echo "帳號:    ${MINIO_ROOT_USER}"
echo "密碼:    ${MINIO_ROOT_PASSWORD}"
echo
echo "查看狀態："
echo "podman ps"
echo "podman logs -f ${CONTAINER_NAME}"

#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME="长沙嘉宏Open AI 配置器"
EXECUTABLE="JiaHongConfigurator"
PKG_NAME="${APP_NAME}-macOS-arm64"
DIST_DIR="dist"
APP_DIR="${DIST_DIR}/${APP_NAME}.app"
PKG_DIR="${DIST_DIR}/${PKG_NAME}"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "错误：macOS 版必须在 macOS 上构建（需要 Xcode Command Line Tools 的 swift / codesign / lipo）。" >&2
  exit 1
fi

if ! command -v swift >/dev/null 2>&1; then
  echo "错误：未找到 swift。请先安装 Xcode Command Line Tools：xcode-select --install" >&2
  exit 1
fi

BUILD_ARGS=(-c release)
if [[ "$(uname -m)" != "arm64" ]]; then
  # 在 Intel Mac 或 x86_64 构建机上交叉编译 Apple Silicon 版本
  BUILD_ARGS+=(--arch arm64)
fi

echo "==> 编译 Swift 原生程序"
swift build "${BUILD_ARGS[@]}"
BIN_DIR="$(swift build "${BUILD_ARGS[@]}" --show-bin-path)"
BIN_PATH="${BIN_DIR}/${EXECUTABLE}"
if [[ ! -f "${BIN_PATH}" ]]; then
  echo "错误：未找到编译产物 ${BIN_PATH}" >&2
  exit 1
fi

ARCHS="$(lipo -archs "${BIN_PATH}")"
if [[ " ${ARCHS} " != *" arm64 "* ]]; then
  echo "错误：编译产物不包含 arm64 架构（当前：${ARCHS}）" >&2
  exit 1
fi

rm -rf "${DIST_DIR}"
mkdir -p "${APP_DIR}/Contents/MacOS" "${APP_DIR}/Contents/Resources"

echo "==> 组装 .app"
cp "${BIN_PATH}" "${APP_DIR}/Contents/MacOS/${EXECUTABLE}"
cp "Resources/Info.plist" "${APP_DIR}/Contents/Info.plist"
printf 'APPL????' > "${APP_DIR}/Contents/PkgInfo"

echo "==> ad-hoc 签名（Apple Silicon 运行所需；内部使用无需开发者账号）"
codesign --force --sign - "${APP_DIR}"
codesign --verify --verbose "${APP_DIR}"

echo "==> 运行内置自检（使用假 Key，写入临时目录）"
SELFTEST_DIR="$(mktemp -d)"
trap 'rm -rf "${SELFTEST_DIR}"' EXIT
"${APP_DIR}/Contents/MacOS/${EXECUTABLE}" --selftest "${SELFTEST_DIR}/models.json"

echo "==> 生成对外压缩包"
mkdir -p "${PKG_DIR}"
ditto "${APP_DIR}" "${PKG_DIR}/${APP_NAME}.app"
cp "使用说明-macOS.txt" "${PKG_DIR}/使用说明.txt"
( cd "${DIST_DIR}" && ditto -c -k --sequesterRsrc --keepParent "${PKG_NAME}" "${PKG_NAME}.zip" )

echo
echo "构建完成："
echo "  应用：${DIST_DIR}/${APP_NAME}.app"
echo "  压缩包：${DIST_DIR}/${PKG_NAME}.zip"

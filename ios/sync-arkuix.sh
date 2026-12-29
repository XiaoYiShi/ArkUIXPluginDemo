#!/bin/bash
set -euo pipefail

IOS_DIR="$(cd "$(dirname "$0")" && pwd)"
EXPORT_DIR="$(cd "$IOS_DIR/../harmony" && pwd)/.arkui-x/ios"

if [ ! -d "$EXPORT_DIR/arkui-x/plugin" ] || [ ! -d "$EXPORT_DIR/frameworks" ]; then
  echo "未找到 plugin 的 ArkUI-X 导出产物，请先在 ArkUIXPluginDemo/harmony 执行跨平台编译。"
  exit 1
fi

rm -rf "$IOS_DIR/arkui-x" "$IOS_DIR/frameworks"
mkdir -p "$IOS_DIR/arkui-x"
cp -R "$EXPORT_DIR/arkui-x/plugin" "$IOS_DIR/arkui-x/plugin"
cp -R "$EXPORT_DIR/arkui-x/systemres" "$IOS_DIR/arkui-x/systemres"
cp -R "$EXPORT_DIR/frameworks" "$IOS_DIR/frameworks"
echo "已同步共享 plugin 包和 iOS 运行时框架到 ArkUIXPluginDemo/ios。"

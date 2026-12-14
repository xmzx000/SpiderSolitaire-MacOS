#!/bin/zsh
set -euo pipefail

PROJECT_DIR="${0:A:h}"
BUILD_DIR="$PROJECT_DIR/.build"
APP_DIR="$PROJECT_DIR/蜘蛛纸牌.app"
ARM64_BUILD_DIR="$BUILD_DIR/universal-arm64"
X86_64_BUILD_DIR="$BUILD_DIR/universal-x86_64"
UNIVERSAL_BUILD_DIR="$BUILD_DIR/universal-app"
ASSET_BUILD_DIR="$BUILD_DIR/app-assets"

build_architecture() {
  local architecture="$1"
  local architecture_build_dir="$2"

  echo "正在构建 $architecture…"
  env \
    CLANG_MODULE_CACHE_PATH="$architecture_build_dir/clang-module-cache" \
    SWIFTPM_MODULECACHE_OVERRIDE="$architecture_build_dir/swiftpm-module-cache" \
    swift build \
      -c release \
      --arch "$architecture" \
      --scratch-path "$architecture_build_dir"
}

build_architecture arm64 "$ARM64_BUILD_DIR"
build_architecture x86_64 "$X86_64_BUILD_DIR"

ARM64_EXECUTABLE="$ARM64_BUILD_DIR/arm64-apple-macosx/release/SpiderSolitaire"
X86_64_EXECUTABLE="$X86_64_BUILD_DIR/x86_64-apple-macosx/release/SpiderSolitaire"
UNIVERSAL_EXECUTABLE="$UNIVERSAL_BUILD_DIR/SpiderSolitaire"

mkdir -p "$UNIVERSAL_BUILD_DIR"
lipo -create \
  "$ARM64_EXECUTABLE" \
  "$X86_64_EXECUTABLE" \
  -output "$UNIVERSAL_EXECUTABLE"

UNIVERSAL_ARCHS="$(lipo -archs "$UNIVERSAL_EXECUTABLE")"
if [[ "$UNIVERSAL_ARCHS" != *arm64* || "$UNIVERSAL_ARCHS" != *x86_64* ]]; then
  echo "通用可执行文件架构校验失败：$UNIVERSAL_ARCHS" >&2
  exit 1
fi
echo "已合并 Universal 2 架构：$UNIVERSAL_ARCHS"

mkdir -p "$ASSET_BUILD_DIR"
xcrun actool "$PROJECT_DIR/AppBundle/Assets.xcassets" \
  --compile "$ASSET_BUILD_DIR" \
  --platform macosx \
  --minimum-deployment-target 12.0 \
  --app-icon AppIcon \
  --output-partial-info-plist "$ASSET_BUILD_DIR/asset-info.plist"

mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
cp "$UNIVERSAL_EXECUTABLE" "$APP_DIR/Contents/MacOS/SpiderSolitaire"
cp "$PROJECT_DIR/AppBundle/Info.plist" "$APP_DIR/Contents/Info.plist"
cp "$ASSET_BUILD_DIR/AppIcon.icns" "$APP_DIR/Contents/Resources/AppIcon.icns"
cp "$ASSET_BUILD_DIR/Assets.car" "$APP_DIR/Contents/Resources/Assets.car"
chmod +x "$APP_DIR/Contents/MacOS/SpiderSolitaire"
codesign --force --deep --sign - "$APP_DIR"
codesign --verify --deep --strict "$APP_DIR"

echo "已生成 Universal 2 应用：$APP_DIR"

#!/bin/zsh
set -euo pipefail

PROJECT_DIR="${0:A:h}"
APP_BUNDLE="$PROJECT_DIR/Barge.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
WEB_DIR="$RESOURCES_DIR/web"
WORK_DIR="$PROJECT_DIR/.mac-build"

[[ -d "$HOME/node24/bin" ]] && export PATH="$HOME/node24/bin:$PATH"

cd "$PROJECT_DIR"
npm install --no-audit --no-fund
npm run build

killall BargeQuickNote myTodoQuickNote 2>/dev/null || true
killall Barge myTodo 2>/dev/null || true
sleep 0.2

rm -rf "$APP_BUNDLE" "$PROJECT_DIR/myTodo.app" "$WORK_DIR"
mkdir -p "$MACOS_DIR" "$WEB_DIR"

cp -R "$PROJECT_DIR/dist/"* "$WEB_DIR/"
cp "$PROJECT_DIR/mac/Info.plist" "$CONTENTS_DIR/Info.plist"

export CLANG_MODULE_CACHE_PATH="$WORK_DIR/clang-module-cache"
swiftc -O \
    -target arm64-apple-macosx14.0 \
    -framework AppKit \
    -framework WebKit \
    "$PROJECT_DIR/mac/main.swift" \
    -o "$MACOS_DIR/Barge"

swiftc -O \
    -target arm64-apple-macosx14.0 \
    -framework AppKit \
    -framework Carbon \
    "$PROJECT_DIR/mac/quicknote.swift" \
    -o "$MACOS_DIR/BargeQuickNote"

cp "$PROJECT_DIR/mac/AppIcon.icns" "$RESOURCES_DIR/AppIcon.icns"

rm -rf "$WORK_DIR"
codesign --force --deep --sign - "$APP_BUNDLE"

echo "Built macOS app at: $APP_BUNDLE"

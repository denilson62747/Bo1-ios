#!/bin/bash
set -e

echo "================================================================="
echo "  BO1 ZOMBIES iOS: Empacotamento IPA de Desenvolvimento (ARM64)"
echo "================================================================="

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"

if [ ! -f "$PROJECT_ROOT/BO1ZombiesiOS.xcodeproj/project.pbxproj" ] || [ ! -f "$PROJECT_ROOT/ios_app/Info.plist" ]; then
    echo "[ERRO] BO1ZombiesiOS.xcodeproj ou ios_app/Info.plist ausente."
    exit 1
fi

if ! command -v xcodebuild >/dev/null 2>&1; then
    echo "[AVISO] xcodebuild nao disponivel neste host Linux."
    echo "Este script deve ser executado no runner macOS M2 do Codemagic (codemagic.yaml)."
    exit 1
fi

CONFIG="${CONFIGURATION:-Debug}"
OUT_DIR="$PROJECT_ROOT/build-ipa"
PAYLOAD_DIR="$OUT_DIR/Payload"
rm -rf "$OUT_DIR"
mkdir -p "$PAYLOAD_DIR"

echo "[1/3] Compilando BO1ZombiesiOS.app ($CONFIG) para iphoneos (arm64)..."
xcodebuild \
    -project BO1ZombiesiOS.xcodeproj \
    -scheme BO1ZombiesiOS \
    -sdk iphoneos \
    -arch arm64 \
    -configuration "$CONFIG" \
    SYMROOT="$OUT_DIR/Derived" \
    CODE_SIGN_IDENTITY="" \
    CODE_SIGNING_REQUIRED=NO \
    CODE_SIGNING_ALLOWED=NO \
    build

APP_PATH="$OUT_DIR/Derived/${CONFIG}-iphoneos/BO1ZombiesiOS.app"
if [ ! -d "$APP_PATH" ]; then
    echo "[ERRO] Bundle .app nao encontrado em $APP_PATH"
    exit 1
fi

echo "[2/3] Copiando bundle para Payload/ e removendo dados proprietarios..."
cp -R "$APP_PATH" "$PAYLOAD_DIR/"

echo "[3/3] Gerando BO1ZombiesiOS-dev.ipa..."
cd "$OUT_DIR"
zip -qr "$PROJECT_ROOT/BO1ZombiesiOS-dev.ipa" Payload
ls -lh "$PROJECT_ROOT/BO1ZombiesiOS-dev.ipa"
echo "[OK] IPA de desenvolvimento gerado: $PROJECT_ROOT/BO1ZombiesiOS-dev.ipa"

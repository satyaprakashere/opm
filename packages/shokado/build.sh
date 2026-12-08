#!/usr/bin/env bash
set -euo pipefail

PKG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Cloning shokado/shokado..."
git clone --depth 1 https://github.com/shokado/shokado.git "$TMP_DIR/shokado"

echo "Building libshokado.a (release)..."
make -C "$TMP_DIR/shokado" RELEASE=1 .build/release/lib/libshokado.a

OS_NAME="$(uname -s)"
case "$OS_NAME" in
    Darwin)
        mkdir -p "$PKG_DIR/lib/darwin"
        cp "$TMP_DIR/shokado/.build/release/lib/libshokado.a" "$PKG_DIR/lib/darwin/libshokado.a"
        echo "✅ Installed lib/darwin/libshokado.a"
        ;;
    Linux)
        mkdir -p "$PKG_DIR/lib"
        cp "$TMP_DIR/shokado/.build/release/lib/libshokado.a" "$PKG_DIR/lib/libshokado.a"
        echo "✅ Installed lib/libshokado.a"
        ;;
    *)
        echo "Unsupported OS: $OS_NAME" >&2
        exit 1
        ;;
esac

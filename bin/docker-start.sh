#!/bin/bash
# Docker でアプリケーションをビルド・起動するスクリプト
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_ROOT"

echo "=== Legacy Bookstore Application - Docker 起動 ==="
echo ""

# 1. 依存ライブラリのダウンロード（ビルドに必要）
if [ ! -f "lib/struts-core-1.3.10.jar" ]; then
    echo "依存ライブラリをダウンロード中..."
    ./scripts/download-deps.sh
    echo ""
fi

# 2. JDK の準備（ビルドに必要）
if [ ! -f ".devcontainer/jdk-1_5_0_22-linux-amd64-rpm.bin" ]; then
    echo "JDK 1.5 をダウンロード中..."
    ./.devcontainer/scripts/download-jdk.sh .devcontainer
    echo ""
fi

# 3. アプリケーションのビルド
echo "アプリケーションをビルド中..."
docker compose --profile build run --rm builder
echo ""

# 4. サービスの起動
echo "Docker サービスを起動中..."
docker compose up -d
echo ""

echo "=== 起動完了 ==="
echo ""
echo "アクセス先:"
echo "  - アプリケーション: http://localhost:8080/legacy-app/"
echo "  - phpMyAdmin:       http://localhost:8082"
echo ""
echo "ログイン情報:"
echo "  admin / admin123"
echo "  manager / manager123"
echo "  clerk / clerk123"
echo ""
echo "停止するには: docker compose down"

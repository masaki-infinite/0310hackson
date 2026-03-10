# Docker セットアップ手順まとめ

このドキュメントは、Legacy Bookstore Application を Docker で起動するために実施した作業をまとめたものです。

> モダナイゼーションの文脈と品質保証の観点については [MODERNIZATION_AND_QUALITY.md](./MODERNIZATION_AND_QUALITY.md) を参照。

---

## 1. Docker 構成の追加

### 作成・変更したファイル

| ファイル | 内容 |
|---------|------|
| `docker-compose.yml` | Tomcat、MySQL、phpMyAdmin の定義。ビルド用 `builder` サービス（`--profile build`）を追加 |
| `bin/docker-start.sh` | 依存 DL → JDK DL → ビルド → 起動を一括実行するスクリプト |
| `scripts/download-deps.sh` | Maven Central からビルドに必要な JAR（Hibernate, Struts, MySQL ドライバ等）をダウンロード |

### 主な設定

- **builder**: `.devcontainer/Dockerfile` を利用。`platform: linux/amd64` で Apple Silicon 対応
- **tomcat**: `dist/` を webapps にマウント。MySQL の起動完了を待機
- **mysql**: 初期化 SQL を `config/mysql/` からマウント
- **phpmyadmin**: Apache の `LimitRequestFieldSize` を 32768 に設定（ヘッダーサイズエラー対策）

---

## 2. 依存関係の準備

### JDK 1.5

- `.devcontainer/scripts/download-jdk.sh .devcontainer` で JDK 1.5.0_22 をダウンロード
- `jsp-api-2.1.jar` の Maven パスを `javax/servlet/jsp/jsp-api/2.1/` に修正

### 依存ライブラリ

- `scripts/download-deps.sh` で Hibernate、Struts、MySQL ドライバ、Commons 等 26 個の JAR を `lib/` にダウンロード

---

## 3. データベースの修正

### `config/mysql/01-create-tables.sql`

- `promotions` テーブルに存在しない `target_audience`, `campaign_id` の INSERT を削除
- `wishlists` テーブルに存在しない `notify_email` の INSERT を削除

### `config/mysql/02-seed-data.sql`

- 存在しない `system_config_bak` と `migration_log` への INSERT をコメントアウト

---

## 4. phpMyAdmin のヘッダーサイズエラー対策

- `config/phpmyadmin/LimitRequestFieldSize.conf` を作成
- `LimitRequestFieldSize 32768` を設定
- `docker-compose.yml` で該当ファイルをコンテナにマウント

---

## 5. ドキュメント

- **README.md** に Docker 起動手順を追記
- コメント付きコマンドのコピペで失敗しないよう、コマンドをシンプルに整理

---

## 6. 起動フロー

### 手動で実行する場合

```bash
# 1. 依存ライブラリ（初回のみ）
./scripts/download-deps.sh

# 2. JDK（初回のみ）
./.devcontainer/scripts/download-jdk.sh .devcontainer

# 3. ビルド
docker compose --profile build run --rm builder

# 4. 起動
docker compose up -d
```

### ワンライナー

```bash
./bin/docker-start.sh
```

### 停止

```bash
docker compose down
```

---

## 7. アクセス先

| サービス | URL |
|---------|-----|
| アプリケーション | http://localhost:8080/legacy-app/ |
| phpMyAdmin | http://localhost:8082 |

### ログイン情報

- `admin` / `admin123`
- `manager` / `manager123`
- `clerk` / `clerk123`

---

## 8. Cursor 上での確認

- **Simple Browser**: `Cmd+Shift+P` → 「Simple Browser: Show」→ URL を入力
- ブラウザ MCP で `http://localhost:8080/legacy-app/login.do` を開いて確認可能

---

## 9. トラブルシューティング

### 外部ブラウザで「何も表示されていない」場合

- ログインページは jQuery を CDN から読み込む（`https://code.jquery.com/jquery-1.12.4.min.js`）
- ネットワークやファイアウォールでブロックされると、表示が崩れることがある
- ブラウザの Cookie やキャッシュを削除して再試行

### phpMyAdmin で「Size of a request header field exceeds server limit」の場合

- ブラウザの Cookie を削除するか、シークレット（プライベート）ウィンドウで試す

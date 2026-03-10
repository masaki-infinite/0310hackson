#!/bin/bash
# ビルドに必要な依存ライブラリを Maven Central からダウンロード
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="$(cd "$SCRIPT_DIR/../lib" && pwd)"
MAVEN="https://repo1.maven.org/maven2"

mkdir -p "$LIB_DIR"
cd "$LIB_DIR"

download() {
    local url="$1"
    local file="$2"
    if [ -f "$file" ]; then
        echo "  [SKIP] $file (exists)"
        return 0
    fi
    echo "  [GET]  $file"
    if command -v wget &>/dev/null; then
        wget -q -O "$file" "$url" || { rm -f "$file"; return 1; }
    else
        curl -sL -o "$file" "$url" || { rm -f "$file"; return 1; }
    fi
}

echo "=== 依存ライブラリのダウンロード ==="

# Hibernate
download "$MAVEN/org/hibernate/hibernate-core/3.6.10.Final/hibernate-core-3.6.10.Final.jar" "hibernate3.jar"
download "$MAVEN/org/hibernate/javax/persistence/hibernate-jpa-2.0-api/1.0.1.Final/hibernate-jpa-2.0-api-1.0.1.Final.jar" "hibernate-jpa-2.0-api-1.0.1.Final.jar"
download "$MAVEN/org/hibernate/hibernate-commons-annotations/3.2.0.Final/hibernate-commons-annotations-3.2.0.Final.jar" "hibernate-commons-annotations-3.2.0.Final.jar"
download "$MAVEN/org/jboss/logging/jboss-logging/3.1.0.GA/jboss-logging-3.1.0.GA.jar" "jboss-logging-3.1.0.GA.jar"

# Hibernate deps
download "$MAVEN/antlr/antlr/2.7.6/antlr-2.7.6.jar" "antlr-2.7.6.jar"
download "$MAVEN/dom4j/dom4j/1.6.1/dom4j-1.6.1.jar" "dom4j-1.6.1.jar"
download "$MAVEN/javassist/javassist/3.12.0.GA/javassist-3.12.0.GA.jar" "javassist-3.12.0.GA.jar"
download "$MAVEN/javax/transaction/jta/1.1/jta-1.1.jar" "jta-1.1.jar"
download "$MAVEN/org/slf4j/slf4j-api/1.6.1/slf4j-api-1.6.1.jar" "slf4j-api-1.6.1.jar"
download "$MAVEN/org/slf4j/slf4j-simple/1.6.1/slf4j-simple-1.6.1.jar" "slf4j-simple-1.6.1.jar"

# MySQL
download "$MAVEN/mysql/mysql-connector-java/5.1.49/mysql-connector-java-5.1.49.jar" "mysql-connector-java-5.1.49.jar"

# Struts 1.3.10
download "$MAVEN/org/apache/struts/struts-core/1.3.10/struts-core-1.3.10.jar" "struts-core-1.3.10.jar"
download "$MAVEN/org/apache/struts/struts-taglib/1.3.10/struts-taglib-1.3.10.jar" "struts-taglib-1.3.10.jar"
download "$MAVEN/org/apache/struts/struts-extras/1.3.10/struts-extras-1.3.10.jar" "struts-extras-1.3.10.jar"
download "$MAVEN/org/apache/struts/struts-el/1.3.10/struts-el-1.3.10.jar" "struts-el-1.3.10.jar"

# Commons
download "$MAVEN/commons-beanutils/commons-beanutils/1.8.0/commons-beanutils-1.8.0.jar" "commons-beanutils-1.8.0.jar"
download "$MAVEN/commons-digester/commons-digester/1.8/commons-digester-1.8.jar" "commons-digester-1.8.jar"
download "$MAVEN/commons-logging/commons-logging/1.1.1/commons-logging-1.1.1.jar" "commons-logging-1.1.1.jar"
download "$MAVEN/commons-validator/commons-validator/1.3.1/commons-validator-1.3.1.jar" "commons-validator-1.3.1.jar"
download "$MAVEN/commons-chain/commons-chain/1.1/commons-chain-1.1.jar" "commons-chain-1.1.jar"
download "$MAVEN/commons-fileupload/commons-fileupload/1.2.2/commons-fileupload-1.2.2.jar" "commons-fileupload-1.2.2.jar"
download "$MAVEN/commons-collections/commons-collections/3.2.1/commons-collections-3.2.1.jar" "commons-collections-3.2.1.jar"

# Other
download "$MAVEN/oro/oro/2.0.8/oro-2.0.8.jar" "oro-2.0.8.jar"
download "$MAVEN/log4j/log4j/1.2.17/log4j-1.2.17.jar" "log4j-1.2.17.jar"

# Compile only (excluded from WAR)
download "$MAVEN/javax/servlet/servlet-api/2.5/servlet-api-2.5.jar" "servlet-api-2.5.jar"
download "$MAVEN/javax/servlet/jsp/jsp-api/2.1/jsp-api-2.1.jar" "jsp-api-2.1.jar"

echo ""
echo "=== ダウンロード完了 ==="

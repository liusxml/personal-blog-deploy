#!/bin/bash
# =============================================================================
# MySQL Exporter 低权限用户初始化脚本（.sh 支持容器环境变量展开）
# 此用户仅供 prom/mysqld-exporter 采集监控指标使用，遵循最小权限原则
# 参考：https://github.com/prometheus/mysqld_exporter#required-grants
# =============================================================================
# ⚠️ 注意：/docker-entrypoint-initdb.d/ 仅在全新空数据目录首次启动时执行。
set -euo pipefail

if [ -z "${MYSQL_EXPORTER_PASSWORD:-}" ]; then
  echo "[02-exporter-user.sh] MYSQL_EXPORTER_PASSWORD 未设置，跳过创建 exporter 用户。"
  exit 0
fi

# 对密码中的单引号进行 SQL 转义，防止特殊字符引发语法错误
ESCAPED_PASSWORD="${MYSQL_EXPORTER_PASSWORD//\'/\'\'}"

MYSQL_PWD="${MYSQL_ROOT_PASSWORD}" mysql --protocol=socket -u root <<-EOSQL
CREATE USER IF NOT EXISTS 'exporter'@'%' IDENTIFIED BY '${ESCAPED_PASSWORD}';
GRANT PROCESS, REPLICATION CLIENT, SELECT ON *.* TO 'exporter'@'%';
FLUSH PRIVILEGES;
EOSQL

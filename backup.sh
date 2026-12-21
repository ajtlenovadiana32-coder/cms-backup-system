#!/usr/bin/env bash
set -Eeuo pipefail

# Укажите реальные пути и имя базы данных перед использованием.
SITE_DIR="${SITE_DIR:-$HOME/wordpress}"
BACKUP_DIR="${BACKUP_DIR:-$HOME/cms-backups}"
DB_NAME="${DB_NAME:-wordpress}"
RETENTION_DAYS="${RETENTION_DAYS:-30}"

DATE="$(date +'%Y-%m-%d_%H-%M-%S')"
LOG_FILE="$BACKUP_DIR/backup.log"

mkdir -p "$BACKUP_DIR"
exec >> "$LOG_FILE" 2>&1

echo "[$(date)] Начало резервного копирования"

if [[ ! -d "$SITE_DIR" ]]; then
  echo "ОШИБКА: каталог сайта не найден: $SITE_DIR"
  exit 1
fi

# Полная копия файлов сайта.
tar -czf "$BACKUP_DIR/files_$DATE.tar.gz" -C "$(dirname "$SITE_DIR")" "$(basename "$SITE_DIR")"

# Копия базы данных. Доступ задаётся безопасно через ~/.my.cnf,
# а не через пароль в командной строке или в Git.
if ! command -v mysqldump >/dev/null 2>&1; then
  echo "ОШИБКА: mysqldump не установлен"
  exit 1
fi
mysqldump --single-transaction "$DB_NAME" | gzip > "$BACKUP_DIR/database_$DATE.sql.gz"

# Проверка, что созданные архивы читаются.
gzip -t "$BACKUP_DIR/database_$DATE.sql.gz"
tar -tzf "$BACKUP_DIR/files_$DATE.tar.gz" >/dev/null

# Ротация: удаляем файлы резервных копий старше заданного срока.
find "$BACKUP_DIR" -type f \( -name 'files_*.tar.gz' -o -name 'database_*.sql.gz' \) -mtime +"$RETENTION_DAYS" -delete

echo "[$(date)] Резервное копирование завершено успешно"

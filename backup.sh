#!/bin/bash

# Резервное копирование CMS-сайта

BACKUP_DIR="$HOME/cms-backups"
SITE_DIR="$HOME/wordpress"
DATE=$(date +%Y-%m-%d_%H-%M)

# Создание папки
mkdir -p "$BACKUP_DIR"

# Создание резервной копии файлов
tar -czf "$BACKUP_DIR/site_$DATE.tar.gz" \
    -C "$(dirname "$SITE_DIR")" "$(basename "$SITE_DIR")"

# Удаление старых копий (старше 30 дней)
find "$BACKUP_DIR" -type f -mtime +30 -delete

echo "Резервное копирование завершено!"
echo "Дата: $DATE"

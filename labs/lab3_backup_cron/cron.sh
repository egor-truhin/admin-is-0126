#!/bin/bash

# Скрипт устанавливает cron-задачу, которая запускает backup.sh каждые 5 минут.

# Проверяем количество аргументов.
# Ожидается ровно один аргумент: абсолютный путь к каталогу.
if [[ $# -ne 1 ]]; then
    echo "Usage: $0 /absolute/path/to/dir"
    exit 1
fi

# Сохраняем путь к каталогу
TARGET_DIR="$1"

# Проверяем, что путь абсолютный.
# Абсолютный путь в Linux начинается с "/"
if [[ "$TARGET_DIR" != /* ]]; then
    echo "Error: path must be absolute"
    exit 1
fi

# Проверяем, что указанный путь существует и является именно каталогом
if [[ ! -d "$TARGET_DIR" ]]; then
    echo "Error: '$TARGET_DIR' is not a directory"
    exit 1
fi

# Получаем каталог, в котором находится текущий скрипт.
# dirname "$0": путь до текущего скрипта
# cd + pwd: преобразует путь в абсолютный
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Формируем полный путь до backup.sh
BACKUP_SCRIPT="$SCRIPT_DIR/backup.sh"

# Формируем строку cron-задачи.
# */5 * * * * означает запуск каждые 5 минут.
# Формат cron: минута, час, день месяца, месяц, день недели
CRON_JOB="*/5 * * * * $BACKUP_SCRIPT $TARGET_DIR"

# Устанавливаем cron-задачу.
# Логика:
# 1. crontab -l получает текущие cron-задачи
# 2. grep -v -F "$BACKUP_SCRIPT" удаляет старые записи для backup.sh, чтобы избежать дублирования
# 3. echo "$CRON_JOB" добавляет новую задачу
# 4. всё передаётся в crontab - для установки обновлённого списка задач
(crontab -l 2>/dev/null | grep -v -F "$BACKUP_SCRIPT"; echo "$CRON_JOB") | crontab -

# Запускаем сервис cron
service cron start

# Сообщение об успешной установке
echo "Cron backup job is installed to run every 5 minutes to directory: $TARGET_DIR"
#!/bin/bash

# Скрипт запускает окружение:
# 1. Поднимает docker-контейнеры
# 2. Запускает nginx внутри основного контейнера
# 3. Делает iptables-скрипт исполняемым
# 4. Применяет firewall-правила
# 5. Открывает интерактивный shell внутри контейнера

set -e

# Запускаем контейнеры в фоне
docker compose up -d

# Запускаем nginx внутри контейнера ais-container
docker compose exec ais-container bash -c "nginx"

# Даём права на выполнение скрипту настройки iptables
docker compose exec ais-container chmod +x /home/labs/lab4_iptables/iptables.sh

# Выполняем настройку firewall и NAT
docker compose exec ais-container /home/labs/lab4_iptables/iptables.sh

# Открываем интерактивный shell внутри контейнера
docker compose exec ais-container bash
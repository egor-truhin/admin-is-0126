#!/bin/bash

# Скрипт запускает окружение:
# 1. Поднимает docker-контейнеры
# 2. Запускает nginx внутри основного контейнера
# 3. Применяет firewall-правила

set -e

# Запускаем контейнеры в фоне
docker compose up -d

# Запускаем nginx внутри контейнера ais-container
docker compose exec ais-container bash -c "nginx"

# Выполняем настройку firewall и NAT
docker compose exec ais-container bash -c "chmod +x /home/labs/lab4_iptables/config_iptables.sh && /home/labs/lab4_iptables/config_iptables.sh"
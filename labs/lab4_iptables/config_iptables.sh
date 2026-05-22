#!/bin/bash

# set -e:
# немедленно завершить скрипт,
# если любая команда вернула ошибку
set -e

# IP первого сетевого интерфейса (eth0)
# Используется для DNAT
ETH0_IP="172.10.0.10"

# Очищаем все существующие правила iptables
iptables -F # INPUT / OUTPUT / FORWARD
iptables -t nat -F # NAT таблица
iptables -X # Удаляем пользовательские цепочки

# Разрешаем уже установленные соединения
# ESTABLISHED - существующие
# RELATED - связанные соединения
# Без этого ответы от сервера ломались бы
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

# Разрешаем loopback интерфейс lo = localhost (127.0.0.1)
iptables -A INPUT -i lo -j ACCEPT
iptables -A OUTPUT -o lo -j ACCEPT

# Разрешаем HTTP только на eth0
# -i eth0 - интерфейс eth0
# -p tcp - TCP протокол
# --dport 80 - порт 80
iptables -I INPUT -i eth0 -p tcp --dport 80 -j ACCEPT

# Разрешаем DNS (UDP 53) только на eth0
iptables -I INPUT -i eth0 -p udp --dport 53 -j ACCEPT

# Блокируем весь остальной входящий трафик на eth0
iptables -A INPUT -i eth0 -j DROP

# Разрешаем SSH только через eth1
# TCP порт 22
iptables -A INPUT -i eth1 -p tcp --dport 22 -j ACCEPT

# Настраиваем DNAT
# Все UDP-пакеты eth1:10000 перенаправляются на eth0:20000
# Таблица nat: используется для трансляции адресов
iptables -t nat -A PREROUTING -i eth1 -p udp --dport 10000 -j DNAT --to-destination $ETH0_IP:20000

# Разрешаем forwarding перенаправленных UDP пакетов
iptables -A FORWARD -i eth1 -o eth0 -p udp --dport 20000 -j ACCEPT

echo "iptables configuration is completed!!!"
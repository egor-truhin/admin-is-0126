#!/bin/bash

# Входной аргумент: IP-адрес с опциональной маской
# Форматы:
# 192.168.0.1
# 192.168.0.1/24
# 192.168.0.1/255.255.255.0
INPUT="$1"

# Проверяем, передан ли аргумент вообще
if [[ -z "$INPUT" ]]; then
    echo "Usage: $0 ip/mask"
    exit 1
fi


# Извлекаем IP-адрес (часть до "/")
IP="${INPUT%/*}"

# Извлекаем маску (часть после "/")
MASK="${INPUT#*/}"

# Если "/" не было, то IP == MASK
# значит маска не указана
if [[ "$IP" == "$MASK" ]]; then
    MASK=""
fi

# Разбиваем IP на октеты по точке
IFS='.' read -r -a octets <<< "$IP"

# Проверяем, что IP состоит ровно из 4 частей
if [[ ${#octets[@]} -ne 4 ]]; then
    echo "Invalid IP address: wrong octets count"
    exit 1
fi

# Проверяем каждый октет IP-адреса
for octet in "${octets[@]}"; do
    # Проверка: только числа
    if ! [[ "$octet" =~ ^[0-9]+$ ]]; then
        echo "Invalid IP address: octet '$octet' is not a number"
        exit 1
    fi

    # Проверка на ведущие нули (например 01, 001)
    if [[ "$octet" =~ ^0[0-9]+$ ]]; then
        echo "Invalid IP address: octet '$octet' has leading zeros"
        exit 1
    fi

    # Проверка диапазона: 0–255
    if (( octet < 0 || octet > 255 )); then
        echo "Invalid IP address: octet '$octet' out of range"
        exit 1
    fi
done

# Если маска не указана — определяем её по классу IP
if [[ -z "$MASK" ]]; then
    # Берём первый октет IP-адреса
    first_octet=${ip%%.*}

    # Класс A: 1–126 → /8
    if (( first_octet >= 1 && first_octet <= 126 )); then
        MASK=8

    # Класс B: 128–191 → /16
    elif (( first_octet >= 128 && first_octet <= 191 )); then
        MASK=16

    # Класс C: 192–223 → /24
    elif (( first_octet >= 192 && first_octet <= 223 )); then
        MASK=24

    # Всё остальное — не поддерживается по условию задачи
    else
        echo "Unknown IP class for this first octet '$first_octet'"
        exit 1
    fi

else
    # Если маска уже указана, обрабатываем два варианта:
    # 1) CIDR (/8, /16, /24)
    # 2) классическая маска (255.255.255.0)
    case "$MASK" in
        "255.0.0.0") MASK=8 ;;
        "255.255.0.0") MASK=16 ;;
        "255.255.255.0") MASK=24 ;;
        8|16|24) ;;
        *)
            echo "Unknown mask '$MASK'"
            exit 1
            ;;
    esac
fi

# Итоговый вывод в нормализованном виде:
# IP/CIDR
echo $IP/$MASK
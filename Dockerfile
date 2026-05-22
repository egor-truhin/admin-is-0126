# Базовый образ Debian 12
FROM debian:12

# Отключаем интерактивные вопросы apt
ENV DEBIAN_FRONTEND=noninteractive

# Устанавливаем необходимые пакеты:
# coreutils - mkdir, date, basename, dirname ...
# tar - архиватор
# cron - планировщик задач
# curl - HTTP-клиент для тестирования
# nginx - веб-сервер
# openssh-server - SSH-сервер
# iptables - настройка firewall/NAT
# netcat-openbsd - тестирование TCP/UDP портов
# bpftrace - eBPF tracing
RUN apt-get update && \
    apt-get install -y \
    coreutils \
    tar \
    cron \
    curl \
    nginx \
    openssh-server \
    iptables \
    netcat-openbsd \
    bpftrace \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Создаём директорию для sshd без неё SSH-сервер не стартует
RUN mkdir -p /run/sshd

# CMD выполняется при старте контейнера
# /usr/sbin/sshd
# запускает SSH daemon
# exec bash
# оставляет контейнер "живым"
CMD ["/bin/bash", "-c", "/usr/sbin/sshd && exec bash"]

# Документируем использование порта 80 (nginx HTTP)
EXPOSE 80
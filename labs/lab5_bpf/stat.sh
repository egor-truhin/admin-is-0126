#!/bin/bash

# Скрипт запускает eBPF-статистику с использованием bpftrace.
# 1. создаёт временный bpftrace-скрипт
# 2. отслеживает создание процессов (fork)
# 3. собирает статистику по родительским процессам
# 4. выводит результат за 10 минут

# Создаём временный файл с bpftrace-программой
# using 'cat <<EOF' позволяет записать многострочный текст в файл

cat > /tmp/stat.bt <<'EOF'
// TRACEPOINT:
// sched:sched_process_fork
// Это kernel tracepoint, который вызывается при fork(). То есть при создании нового процесса (и часто потоков тоже, в зависимости от реализации clone()).
tracepoint:sched:sched_process_fork
{
    // Добавляем информацию о родительском процессе в map с увеличенным счетчиком для каждого события появления
    @spawn[args->parent_pid, str(args->parent_comm)] += 1;
}

// BEGIN блок выполняется один раз при старте скрипта
BEGIN
{
    printf("Starting process spawn statistics monitoring...\n");
}

// Повторяем каждые 10 минут
interval:s:600
{
    printf("\n===== 10-minute stats gen =====\n");
    print(@spawn);
    clear(@spawn);
    exit();
}
EOF

# Запуск bpftrace программы
# - компилируем eBPF программу
# - загружаем её в kernel
# - начинаем сбор событий
bpftrace /tmp/stat.bt
# Администрирование информационных систем. (5 семестр, РИС-23-1бз)

## Задание:

Выполнить 5 лабораторных работ.  
Для выполнения заданий можно использовать докер и другие любые вм.  
На винде можно использовать OracleVM. 
Лучше всего будет, если хост будет Линукс и в нем будет подниматься докер.

---

> ## Стек
> - Docker Desktop для Windows 4.74.0
> - Docker 29.4.3
> - bash 4.4.23 в Windows
> - ОС в контейнере - Debian 12 (bash 5.2.15 в контейнере)

## Запуск
Сначала запустить Docker Desktop, в bash перейти в корень проекта.
```bash
./build.sh # запустить сборку

./run.sh # запустить контейнер

docker ps # посмотреть список контейнеров
```

![img.png](img/start.png)

```bash
docker exec -it ais-container bash # Зайти внутрь контейнера 
# (а можно открыть контейнер прямо в Docker Desktop, там тоже есть консоль)
```

## Остановка
```bash
./stop.sh
```
---

## Лабораторная 1. IP
### Задание:
- Написать скрипт на sh/bash/zsh, который будет принимать на вход IP адрес и, опционально, маску сети в любой из форм: 192.168.0.1 или 192.168.0.1/24 или 192.168.0.1/255.255.255.0 и на выходе печатать этот IP адрес и маску в стандартной форме: 192.168.0.1/24.
- Если маска не указана, то ее необходимо вычислить, понимая к какому классу сетей принадлежит IP (т.е. к A, B или C)

### Решение:
Реализован скрипт, который:
- Принимает аргумент в виде IP адреса и маски;
- Разделяет IP и маску, проверяет их по отдельности на правильность написания;
- Вычисляет CIDR маски, если не задано;
- Выводит результат с IP-адресом и CIDR маски.

### Использование
```bash
/home/labs/lab1_ip/ip.sh 192.168.0.1
```
```bash
/home/labs/lab1_ip/ip.sh 192.168.0.1/24
```
```bash
/home/labs/lab1_ip/ip.sh 192.168.0.1/255.255.255.0
```


### Пример вывода
```
192.168.0.1/24
```
```
192.168.0.1/24
```
```
192.168.0.1/24
```

![img.png](img/ip.png)

---

## Лабораторная 2. Backup
### Задание:
- Написать скрипт бэкапа каталога с периодам раз в 5 минут, в каталог архивов с именем типа dir-date-time.tgz, где:
    - `dir` - имя каталога;
    - `date` - дата создания архива вида 2021-01-01;
    - `time` - время создания архива вида 23:15.
- Скрипт получает на вход один аргумент, полное имя каталога: /path/to/dir. Необходимо выводить ошибку, если путь будет относительным или аргумент - не каталог.
- В качестве архиватора можно использовать tar (.tar, .tgz) или cpio.


### Решение:
Реализован скрипт, который каждые 5 минут будет сохранять архив в директорию `/home/backups/`, используя цикл с задержкой, без использования `cron` или `systemd`.


### Использование
```bash
/home/labs/lab2_backup/backup.sh /home/labs/lab2_backup/files/
```

### Пример вывода
```
Backup created: /home/backups/test1-2026-05-12-22:25.tgz
Backup created: /home/backups/test1-2026-05-12-22:30.tgz
```

---

Лабораторная 3. Scheduling
### Задание:
- На основе предыдущего скрипта (Лабораторная 2) сделать систему бэкапа каталога с периодом раз в 5 минут на основе cron и systemd (для systemd проще всего использовать его таймеры).

### Решение:
Реализован скрипт, который каждые 5 минут будет сохранять архив в директорию `/home/backups/`, используя планировщик задач cron.

[!IMPORTANT]
### Использование
```bash
/home/labs/lab3_backup_cron/cron.sh /home/labs/lab3_backup_cron/files/
```

### Пример вывода
```
Starting periodic command scheduler: cron.
Cron backup job is installed to run every 5 minutes to directory: /home/labs/lab3_backup_cron/files/
```

![img.png](img/cron.png)

---

## Лабораторная 4. Packet Filtering
### Задание:
- Создать конфигурацию из Apache2 (или nginx) и iptables для линукса с двумя сетевыми картами, которая:
    - блокирует весь входящий трафик на первом адаптере кроме TCP на порту 80 и UDP на порту 53;
    - позволит подключаться ssh'ем к этому серверу только со второй сетевой карты;
    - все входящие пакеты на UDP порт 10000 второго адаптера, перенаправляет на UDP порт 20000 первого адаптера.

### Решение:
Реализован скрипт, который настраивает `iptables` в контейнере `Docker` с двумя сетевыми адаптерами в соответствии с пунктами в задании.
Для проверки был также реализован контейнер `ais-lab4-container` чтобы с него можно было делать запросы `curl` и подключение через `ssh`.


### Использование
При старте контейнер сразу запускает скрипт с настройкой `iptables`. Ниже написаны команды для проверки конфигурации сетевых адаптеров.
Команды следует начать выполнять из контейнера `ais-container`, который сразу подключается к терминалу при запуске скрипта `run.sh`
```bash
ip addr show # Вывести информацию о сетевых интерфейсах
```
```bash
iptables -L -v -n # Вывести правила фильтрации
```
```bash
iptables -t nat -L PREROUTING -v -n # Вывести правила перенаправления (DNAT)
```
```bash
exit # Выйти из контейнера
```
```bash
sudo docker exec -it ais-lab4-container bash # Зайти в контейнер для тестирования
```
```bash
curl http://172.10.0.10 # Запрос к nginx через eth0 (Разрешено)
```
```bash
curl http://172.11.0.10 # Запрос к nginx через eth1 (Разрешено)
```
```bash
ssh root@172.10.0.10 # Подключиться к shh через eth0 (Заблокировано)
```
```bash
ssh root@172.11.0.10 # Подключиться к shh через eth1 (Разрешено)
```


### Пример вывода
<details>
 <summary>Вывод команды ip addr show</summary>
 
```
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host
       valid_lft forever preferred_lft forever
2: eth0@if76: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP group default
    link/ether a6:c7:ef:91:99:38 brd ff:ff:ff:ff:ff:ff link-netnsid 0
    inet 172.11.0.10/24 brd 172.11.0.255 scope global eth0
       valid_lft forever preferred_lft forever
3: eth1@if78: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP group default
    link/ether c6:92:47:4c:19:6b brd ff:ff:ff:ff:ff:ff link-netnsid 0
    inet 172.10.0.10/24 brd 172.10.0.255 scope global eth1
       valid_lft forever preferred_lft forever
```
</details>


<details>
<summary>Вывод команды iptables -L -v -n</summary>

```
Chain INPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination
    0     0 ACCEPT     17   --  eth0   *       0.0.0.0/0            0.0.0.0/0            udp dpt:53
    0     0 ACCEPT     6    --  eth0   *       0.0.0.0/0            0.0.0.0/0            tcp dpt:80
    0     0 ACCEPT     0    --  *      *       0.0.0.0/0            0.0.0.0/0            state RELATED,ESTABLISHED
    0     0 ACCEPT     0    --  lo     *       0.0.0.0/0            0.0.0.0/0
    0     0 DROP       0    --  eth0   *       0.0.0.0/0            0.0.0.0/0
    0     0 ACCEPT     6    --  eth1   *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22

Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination
    0     0 ACCEPT     17   --  eth1   eth0    0.0.0.0/0            0.0.0.0/0            udp dpt:20000

Chain OUTPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination
    0     0 ACCEPT     0    --  *      lo      0.0.0.0/0            0.0.0.0/0
```
</details>

<details>
<summary>Вывод команды iptables -t nat -L PREROUTING -v -n</summary>

```
Chain PREROUTING (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination
    0     0 DNAT       17   --  eth1   *       0.0.0.0/0            0.0.0.0/0            udp dpt:10000 to:172.10.0.10:20000
```
</details>


<details>
<summary>Вывод команды curl http://172.10.0.10</summary>

```
...
<title>Welcome to nginx!</title>
...
```
</details>


<details>
<summary>Вывод команды curl http://172.11.0.10</summary>

```
...
<title>Welcome to nginx!</title>
...
```
</details>


<details>
<summary>Вывод команды ssh root@172.10.0.10</summary>

```
ssh: connect to host 172.10.0.10 port 22: Connection timed out
```
</details>


<details>
<summary>Вывод команды ssh root@172.11.0.10</summary>

```
root@172.11.0.10's password:
```
</details>

---

## Лабораторная 5. eBPF
### Задание:
- Используя eBPF собрать статистику по количеству запущенных процессов/тредов в системе за период 10 минут в разрезе какой процесс/сколько запускает.
- Учесть, что запустить новый процесс можно несколькими способами.

### Решение:
Реализован скрипт для сборка статистики по запущенным процессам.
Для выполнения лабораторной работы использован инструмент `bpftrace`, который запускает `eBPF‑программы` и собирает данные о работе ядра `Linux`.  
Скрипт подписывается на `tracepoint sched_process_fork`, фиксирующий все события создания новых процессов и потоков (через системные вызовы fork, vfork, clone, posix_spawn).  
Так как контейнеры не имеют собственного ядра и используют ядро хоста, eBPF всегда работает на уровне ядра хоста.  
Поэтому в контейнер были проброшены системные каталоги (/sys, /lib/modules, /usr/src) и необходимые права, чтобы bpftrace имел доступ к данным ядра.

### Использование
```bash
chmod +x /home/labs/lab5_bpf/stat.sh
```
```bash
/home/labs/lab5_bpf/stat.sh
```

### Пример вывода
<details>
<summary>Пример вывода скрипта</summary>

```
Attaching 3 probes...
Starting process spawn statistics monitoring...

===== 10-minute stats gen =====
@spawn[38507, runc]: 1
@spawn[38509, runc]: 1
@spawn[38514, runc:[1:CHILD]]: 1
@spawn[38314, containerd-shim]: 1
@spawn[38513, runc:[0:PARENT]]: 1
@spawn[38515, sh]: 1
@spawn[38505, runc]: 1
@spawn[38518, runc:[2:INIT]]: 1
@spawn[38510, runc]: 2
@spawn[38515, runc:[2:INIT]]: 4
@spawn[38503, runc]: 6
```

</details>

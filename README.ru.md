# Linux Kernel & SecOps 3D Lab (`linux_kernel_3d`)

![Platform](https://shields.io)
![Engine](https://shields.io)
![License](https://shields.io)
![Version](https://shields.io)

Интерактивный 3D-комплекс визуализации архитектуры ОС Linux, аппаратной платформы, телеметрии ядра и сценариев сетевой безопасности в реальном времени на базе воксельного движка **Luanti**.

## Архитектура 3D-пространства

```text
  [ Y = 34..48 ]  LEVEL 4: LIVE PROCESS GRAPH (/htop3d)
                  └── Дерево процессов (/proc): PID -> PPID, состояния R/S/D, сквозные нити до CPU/RAM
                          │ (Hardware Protection Barrier: Ring 3 <-> Ring 0)
  [ Y = 26..28 ]  LEVEL 3: USER SPACE (Ring 3)
                  └── Терминалы системных вызовов: sys_read(), sys_fork(), sys_mmap(), sys_socket()
                          │ (Syscall Gates)
  [ Y = 18..20 ]  LEVEL 2: KERNEL SPACE (Ring 0)
                  └── Подсистемы ядра: CFS Scheduler | MMU | VFS | Netfilter & Socket Stack
                          │ (IRQ & Bus Traces)
  [ Y = 10..13 ]  LEVEL 1: HARDWARE PLATFORM (Motherboard)
                  └── CPU Cores + L1/L2/L3 Cache | DDR4 RAM | SATA AHCI | PCIe WLAN ──┐
                          │ (POST / ACPI / GRUB2)                                     │
  [ Y =  2..4  ]  LEVEL 0: UEFI FIRMWARE                                              │
                  └── AMI SPI Flash ROM + EFI System Partition                        │
                                                                                      ▼
  [ Z = 15..84 ]  EXTERNAL NETWORK TOPOLOGY (/net_map & /sec_lab)
                  └── WLAN NIC ══> Gateway & DNS ══> Carrier/ISP ══> Upstream DNS ══> Internet (:443)
                                      └── [SecOps Console: SYN Flood | DNS Spoof | Port Scan | ARP MITM]
```

## Системные требования и развёртывание
1. **ОС:** Debian GNU/Linux 13 (или совместимый дистрибутив с смонтированными `/proc` и `/sys`).
2. **Движок:** Luanti (Minetest) с поддержкой LuaJIT.
3. **Настройка прав доступа:** для чтения телеметрии ядра добавьте мод в список доверенных в `~/.minetest/minetest.conf`:
   ```ini
   secure.trusted_mods = linux_kernel_3d
   ```

## Команды управления в игре

| Команда | Назначение |
| :--- | :--- |
| `/kernel` | Построение 4-уровневого комплекса (`UEFI BIOS` → `Hardware` → `Kernel Space` → `User Space`) |
| `/htop3d` | Запуск живого 3D-диспетчера процессов (`/proc`) со сквозными связями до железа |
| `/net_map` | Построение внешней сетевой магистрали (`Gateway` → `ISP` → `DNS` → `Internet :443`) |
| `/sec_lab` | Установка Пульта Сисадмина и подключаемого киберполигона сетевых атак |
| `/tp_os` | Меню быстрой телепортации между всеми уровнями и сетевыми узлами |
| `/glitch_test` | Кратковременный стресс-импульс нагрузки CPU для проверки реакции планировщика |
| `/clear_ents` | Очистка временных 3D-сущностей в радиусе 120 блоков |

## Структура репозитория
* `init.lua` — регистрация воксельных узлов, генератор 4-уровневой архитектуры, симуляция POST-загрузки.
* `sys_probe.lua` — Автоопределение CPU, RAM, активного сетевого интерфейса, локального IP и шлюза через `/proc`.
* `proc_graph.lua` — парсер `/proc`, расчёт иерархии `PPID` и рендеринг 3D-графа процессов.
* `irq_glitch.lua` — мониторинг `/proc/stat`, `/proc/loadavg` и `/proc/net/dev`.
* `net_topology.lua` — генератор сетевых башен и трассировка пакетов `RX/TX`.
* `net_sec_lab.lua` — прямой разбор `/proc/net/tcp` и `/proc/net/udp`, консоль SecOps и эмиттеры сценариев атак.
* `teleports.lua` — система пространственной навигации.
* `docs/` — проектная документация ([ТЗ](docs/TZ.md), [Архитектура](docs/ARCHITECTURE.md), [Отчёт](docs/REPORT.md)).

## Лицензия
Проект распространяется под лицензией **MIT**. Подробности см. в файле [LICENSE](LICENSE).
## Правовой кейс и модельная документация (`docs/legal-case-study/`)

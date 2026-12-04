# Linux Kernel & SecOps 3D Lab (`linux_kernel_3d`)

**Language:** **English** | [Русский](README.ru.md)

![Platform](https://shields.io)
![Engine](https://shields.io)
![License](https://shields.io)
![Version](https://shields.io)

A real-time interactive 3D visualization suite for Linux kernel architecture, hardware platform telemetry, and network security incident simulation built on the **Luanti** voxel engine.

## 3D Spatial Architecture

```text
  [ Y = 34..48 ]  LEVEL 4: LIVE PROCESS GRAPH (/htop3d)
                  └── Live /proc Process Tree: PID -> PPID, R/S/D states, direct traces to CPU/RAM
                          │ (Hardware Protection Barrier: Ring 3 <-> Ring 0)
  [ Y = 26..28 ]  LEVEL 3: USER SPACE (Ring 3)
                  └── System Call Gates: sys_read(), sys_fork(), sys_mmap(), sys_socket()
                          │ (Syscall Gates)
  [ Y = 18..20 ]  LEVEL 2: KERNEL SPACE (Ring 0)
                  └── Core Subsystems: CFS Scheduler | MMU | VFS | Netfilter & Socket Stack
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

## System Requirements & Setup
1. **OS:** Debian GNU/Linux 13 (or any Linux distribution with mounted `/proc` and `/sys` pseudo-filesystems).
2. **Engine:** Luanti (formerly Minetest) with LuaJIT enabled.
3. **Trusted Environment Configuration:** To grant read-only access to `/proc` and `/sys` telemetry, add the mod to `secure.trusted_mods` in `~/.minetest/minetest.conf`:
   ```ini
   secure.trusted_mods = linux_kernel_3d
   ```

## In-Game Commands

| Command | Description |
| :--- | :--- |
| `/kernel` | Generates the 4-tier system complex (`UEFI BIOS` → `Hardware` → `Kernel Space` → `User Space`) |
| `/htop3d` | Launches the live `/proc` 3D process dependency graph with hardware trace lines |
| `/net_map` | Builds the external network topology (`Gateway` → `ISP` → `Upstream DNS` → `Internet :443`) |
| `/sec_lab` | Deploys the SysAdmin & SecOps diagnostic console and network attack simulation lab |
| `/tp_os` | Opens the quick-teleportation menu across all system layers and network nodes |
| `/glitch_test` | Triggers a 5-second CPU load pulse to observe scheduler and telemetry behavior |
| `/clear_ents` | Removes temporary 3D entities within a 120-node radius |

## Repository Structure
* `init.lua` — Voxel node definitions, 4-tier architecture builder, cold-boot POST sequence simulation.
* `sys_probe.lua` — Auto-discovery of CPU, RAM, active network interface, local IP, and default gateway via `/proc`.
* `proc_graph.lua` — `/proc` process parser, `PPID` tree depth calculation, 3D graph and hardware trace renderer.
* `irq_glitch.lua` — Real-time `/proc/stat`, `/proc/loadavg`, and `/proc/net/dev` telemetry engine.
* `net_topology.lua` — External network tower builder and `RX/TX` packet flow visualizer.
* `net_sec_lab.lua` — Direct `/proc/net/tcp` & `/proc/net/udp` socket parser, SecOps UI console, and particle-spawner attack scenarios.
* `teleports.lua` — Spatial navigation and floor teleportation system.
* `docs/` — Technical documentation ([Technical Specification](docs/TZ.md), [Architecture](docs/ARCHITECTURE.md), [Implementation Report](docs/REPORT.md)).

## License
Distributed under the **MIT License**. See [LICENSE](LICENSE) for more information.

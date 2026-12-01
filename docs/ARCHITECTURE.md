# Architectural Specification

## 1. Codebase Modularity
* `init.lua` — Entry point, voxel node registration, 4-layer architecture generator, POST boot simulation.
* `sys_probe.lua` — Auto-discovery of CPU, RAM, active network interface, local IP, and default gateway via `/proc`.
* `proc_graph.lua` — `/proc` process table parser, `PPID` hierarchy depth solver, 3D graph & hardware trace renderer.
* `irq_glitch.lua` — CPU load (`/proc/stat`, `/proc/loadavg`) and network throughput (`/proc/net/dev`) telemetry.
* `net_topology.lua` — External network infrastructure generator and `RX/TX` packet stream visualizer with link-state detection.
* `net_sec_lab.lua` — Direct kernel socket table parser (`/proc/net/tcp`, `/proc/net/udp`), SecOps diagnostic UI, and server-side particle spawners (`add_particlespawner`) for attack scenarios.
* `teleports.lua` — Inter-layer spatial teleportation system.

## 2. 3D Coordinate Layout
* `Y = 2..4` — Level 0: AMI UEFI BIOS Firmware & EFI System Partition.
* `Y = 10..13` — Level 1: Motherboard Hardware (CPU, Cache, RAM, PCH, Wi-Fi NIC).
* `Y = 18..20` — Level 2: Kernel Space (`Ring 0`).
* `Y = 25` — Hardware Protection Barrier (`Ring 3 <-> Ring 0`).
* `Y = 26..28` — Level 3: User Space (`Ring 3`).
* `Y = 34..48` — Level 4: Dynamic 3D Process Graph (`/htop3d`).
* `Z = 15..84` — External Network Backbone (Gateway/DNS -> ISP Core -> Upstream DNS -> Internet `:443`).

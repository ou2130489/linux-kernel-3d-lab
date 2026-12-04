# Implementation & Optimization Report

## 1. Key Engineering Milestones
1. Designed and implemented a 4-tier voxel model of a computing system (`UEFI BIOS` -> `Hardware Platform` -> `Kernel Space` -> `User Space`), tailored to an x86_64 architecture (Intel Alder Lake-N, DDR4, SATA AHCI, PCIe WLAN).
2. Integrated safe, strictly read-only telemetry extraction from the Linux `/proc` and `/sys` pseudo-filesystems via Luanti's `secure.trusted_mods` environment.
3. Built a pluggable SecOps simulation lab featuring 4 attack scenarios (`SYN Flood`, `DNS Spoofing`, `Port Scan`, `ARP MITM`), live diagnostic utilities, and interactive mitigation steps (`tcp_syncookies`, `nftables`, `DNSSEC/DoT`, `Static ARP`).

## 2. Performance Optimizations
* **Direct Kernel Table Parsing:** Migrated active socket discovery from external subprocess spawning (`io.popen`) to direct hexadecimal parsing of `/proc/net/tcp` and `/proc/net/udp`, eliminating fork/exec overhead.
* **Client-Server Network Traffic Reduction:** Disabled static chunk serialization (`static_save = false`) for transient 3D entities and migrated high-volume attack particle streams to server-side emitters (`minetest.add_particlespawner`), preventing packet quota saturation.
* **Hardware & Network Auto-Discovery (`sys_probe.lua`):** Eliminated hardcoded hardware names (`Intel N95`, `wlp1s0`) and static IP addresses by parsing `/proc/cpuinfo`, `/proc/meminfo`, `/proc/net/route`, and `/proc/net/fib_trie` at startup.
* **Lock-Free Process Inspection:** Replaced cascading `ps` subprocess calls in `proc_graph.lua` with direct `/proc/[pid]/stat` parsing, cutting CPU and fork overhead.
* **Entity Pooling & Async Console:** Implemented object pooling for socket beacons (`net_sec_lab.lua`), pre-cached texture strings to reduce LuaJIT GC pressure, and offloaded diagnostic commands (`ss`, `ip`) to background worker threads via `minetest.handle_async`.

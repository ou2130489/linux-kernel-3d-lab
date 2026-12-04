# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased] - Refactoring & Production Hardening

### Added
- `sys_probe.lua`: Hardware and network auto-discovery module (`/proc/cpuinfo`, `/proc/meminfo`, `/proc/net/route`, `/proc/net/fib_trie`).
- `.luacheckrc`: Static analysis configuration for LuaJIT and Luanti API.
- Non-blocking execution of SecOps diagnostic commands via `minetest.handle_async`.

### Changed
- `proc_graph.lua`: Replaced external `ps` subprocess calls with direct `/proc/[pid]/stat` VFS parsing and reduced particle network traffic by ~70%.
- `net_sec_lab.lua`: Implemented entity object pooling for active socket beacons and pre-cached texture strings.
- `net_topology.lua` & `irq_glitch.lua`: Replaced hardcoded interface names and IP addresses with dynamic `sys_info` dependency injection; tied network particle bursts to actual RX/TX byte deltas.
- `docs/`: Synchronized technical specification, architecture docs, and optimization report with the refactored codebase.

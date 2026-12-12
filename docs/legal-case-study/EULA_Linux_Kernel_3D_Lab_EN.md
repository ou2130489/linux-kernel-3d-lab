# END USER LICENSE AGREEMENT (EULA)
**Software Suite: «Linux Kernel & SecOps 3D Lab» (`linux_kernel_3d`)**

> **IMPORTANT NOTICE:** Please read this End User License Agreement (**"Agreement"**) carefully before installing, copying, or running the Software. By adding the Software identifier to the Luanti engine configuration, executing visualization commands, or otherwise using the Software, you unconditionally accept and agree to be bound by the terms of this Agreement. If you do not agree to these terms, do not install or use the Software and immediately delete all copies from your systems.

---

## 1. Definitions
* **"Software"** means the *Linux Kernel & SecOps 3D Lab (`linux_kernel_3d`)* software module, comprising Lua source code files (`init.lua`, `sys_probe.lua`, `proc_graph.lua`, `irq_glitch.lua`, `net_topology.lua`, `net_sec_lab.lua`, `teleports.lua`, and accompanying documentation), designed for interactive 3D visualization of Linux kernel architecture and network security incident simulation.
* **"Licensor"** means the individual author and copyright holder owning exclusive intellectual property rights to the Software.
* **"Licensee" (or "You")** means the individual or legal entity lawfully installing and using the Software under this Agreement.
* **"Host Software"** means the third-party **Luanti** (formerly Minetest) voxel engine and the **GNU/Linux** operating system required to execute the Software.

## 2. Grant of License & Permitted Use
2.1. **License Grant:** Subject to your compliance with this Agreement, Licensor grants you a revocable, non-exclusive, non-transferable, limited license to install, reproduce, and execute the Software on computing devices owned or controlled by you worldwide.  
2.2. **Permitted Purpose:** The Software is licensed strictly for educational, research, training, and visual demonstration purposes within isolated test environments.  
2.3. **Restrictions:** You shall not:
* decompile, disassemble, reverse-engineer, or modify the Software to bypass technical limitations or create derivative commercial products;
* distribute, rent, lease, sublicense, sell, or host the Software as a commercial service bureau or SaaS offering without Licensor's prior written consent;
* remove, obscure, or alter any copyright notices, trademark attributions, or disclaimers contained within the Software files.

## 3. Security Configuration & Trusted Environment (`trusted_mods`)
3.1. To read real-time kernel telemetry from `/proc` and `/sys` pseudo-filesystems, the Software requires elevated privileges within the Host Software via the configuration directive `secure.trusted_mods = linux_kernel_3d` in `minetest.conf`.  
3.2. You expressly acknowledge and understand that enabling `secure.trusted_mods` disables the built-in Lua execution sandbox of the Luanti engine for this module.  
3.3. **Environment Isolation Responsibility:** You are solely responsible for configuring access controls and isolating the execution environment (deployment inside an isolated virtual machine or sandboxed container is strongly recommended). Licensor shall not be liable for any direct, indirect, incidental, or consequential damages, data exposure, or system instability resulting from improper privilege configuration, deployment on production servers, or unauthorized tampering with module files.

## 4. SecOps Incident Simulation Disclaimer
4.1. The functionality provided in `net_sec_lab.lua` (including `/sec_lab` commands and `SYN Flood`, `DNS Spoof`, `Port Scan`, and `ARP MITM` scenarios) is intended **strictly for visual simulation and educational training in an isolated environment**.  
4.2. All attack scenarios are rendered exclusively via internal 3D particle effects within the Luanti game engine, do not generate real malicious network packets, and are not designed for penetration testing, vulnerability scanning, or interfering with external networks.  
4.3. You agree not to use the Software in violation of applicable computer fraud, abuse, or cybersecurity laws in any jurisdiction.

## 5. Privacy & Local System Telemetry
5.1. During operation, the Software reads local host telemetry, including active process lists (`PID`), CPU and memory metrics, local IP addresses, routing tables, and open network sockets.  
5.2. The Software operates entirely locally (**On-Premise**) within your infrastructure and does not transmit collected telemetry, logs, or personal data to external servers controlled by Licensor.  
5.3. When deploying the Software within a corporate network, you are solely responsible for safeguarding trade secrets and confidential metadata (such as sensitive command-line arguments) that may be displayed inside the 3D visualization interface.

## 6. Third-Party Components & Trademarks
6.1. The Software interoperates with third-party open-source components governed by their respective licenses, which are not modified by this Agreement:
* **Luanti (Minetest) Voxel Engine** — licensed under **GNU LGPL v2.1+**.
* **Linux Operating System Kernel** — licensed under **GNU GPL v2**.

6.2. **Trademark Attribution:** **Linux®** is the registered trademark of Linus Torvalds in the U.S. and other countries. References to Linux in the Software title and documentation are made strictly for descriptive purposes to identify operating system compatibility under nominative fair use principles. This Software is an independent project and is neither sponsored, endorsed, nor affiliated with Linus Torvalds or **The Linux Foundation**.

## 7. Disclaimer of Warranties & Limitation of Liability
7.1. **AS IS Provision:** THE SOFTWARE IS PROVIDED **"AS IS"** AND **"WITH ALL FAULTS"**, WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE, AND NON-INFRINGEMENT.  
7.2. Licensor does not warrant that the Software will operate uninterrupted, error-free, or across all Linux distributions and Luanti engine builds.  
7.3. **Limitation of Liability:** TO THE MAXIMUM EXTENT PERMITTED BY APPLICABLE LAW, IN NO EVENT SHALL LICENSOR BE LIABLE FOR ANY LOSS OF PROFITS, LOSS OF DATA, BUSINESS INTERRUPTION, OR INDIRECT, SPECIAL, OR CONSEQUENTIAL DAMAGES ARISING OUT OF THE USE OR INABILITY TO USE THE SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGES.

## 8. Term, Termination & Governing Law
8.1. This Agreement remains effective until terminated. Your rights under this Agreement will terminate automatically without notice if you fail to comply with any of its terms. Upon termination, you must cease all use of the Software and destroy all copies in your possession.  
8.2. This Agreement shall be governed by and construed in accordance with international commercial law principles and the substantive laws of the Licensor's jurisdiction, without regard to conflict of law provisions.

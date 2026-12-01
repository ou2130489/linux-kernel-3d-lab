local mod_storage = minetest.get_mod_storage()
local ie = minetest.request_insecure_environment and minetest.request_insecure_environment()

local function c_cyan(t) return minetest.colorize("#00f0ff", t) end
local function c_lime(t) return minetest.colorize("#39ff14", t) end
local function c_gold(t) return minetest.colorize("#ffcc00", t) end

local function reg_gnode(name, desc, color, light, alpha, box, info)
    local tex = "default_obsidian.png^(default_glass.png^[colorize:" .. color .. ":215)"
    minetest.register_node("linux_kernel_3d:" .. name, {
        description = desc,
        tiles = {tex},
        drawtype = box and "nodebox" or (alpha and "glasslike" or "normal"),
        node_box = box and {type = "fixed", fixed = box} or nil,
        paramtype = (box or alpha) and "light" or "none",
        sunlight_propagates = true,
        walkable = not box,
        light_source = light or 6,
        use_texture_alpha = alpha and "blend" or "opaque",
        groups = {cracky = 3},
        on_construct = function(pos)
            if info then minetest.get_meta(pos):set_string("infotext", info) end
        end,
    })
end

reg_gnode("bios_pcb", "AMI UEFI Firmware Layer", "#1a1200", 4)
reg_gnode("bios_chip", "AMI SPI Flash ROM", "#ffcc00", 14, false, nil,
    "AMI UEFI BIOS v.JYD4_T140AN_H4C10S5F92000 (19.04.2025)\nЭтап 0: POST и инициализация ACPI.")
reg_gnode("efi_gpt", "EFI & GRUB2 Bootloader", "#00f0ff", 11, false, nil,
    "EFI / GRUB2: Загрузка ядра vmlinuz и initramfs.")

reg_gnode("pcb_base", "Motherboard PCB (Alder Lake-N)", "#071120", 3)
reg_gnode("cpu_core", "Intel N95 Core (3.4 GHz)", "#ff2a55", 14, false, nil,
    "Intel(R) N95 Core (Alder Lake-N)\nL1d: 128 KiB | L1i: 256 KiB")
reg_gnode("cpu_l2", "L2 Cache (2 MiB)", "#ff6600", 12, false, nil, "L2 Cache: 2 MiB Shared")
reg_gnode("cpu_l3", "L3 Smart Cache (6 MiB)", "#ffaa00", 12, false, nil, "L3 Smart Cache: 6 MiB")
reg_gnode("gpu_uhd", "Intel UHD Graphics (00:02.0)", "#00aaff", 12, false, nil, "Intel Alder Lake-N UHD Graphics")
reg_gnode("heatsink", "Copper Heatpipe", "#b87333", 5, false, {-0.45, -0.5, -0.2, 0.45, 0.2, 0.2})
reg_gnode("ram_stick", "16GB DDR4 Memory Bank", "#00ff88", 11, false, nil, "16 GB DDR4 RAM (NUMA node0)")
reg_gnode("pch_sata", "SATA AHCI Controller (00:17.0)", "#ff9900", 11, false, nil, "Intel SATA AHCI Controller")
reg_gnode("pch_usb", "USB 3.2 xHCI (00:14.0)", "#39ff14", 10, false, nil, "Intel USB 3.2 xHCI Controller")
reg_gnode("pch_audio", "HD Audio (00:1f.3)", "#ff00aa", 10, false, nil, "Intel PCH HD Audio")
reg_gnode("wifi_chip", "Realtek RTL8821CE (wlp1s0)", "#bd00ff", 14, false, nil,
    "Realtek RTL8821CE 802.11ac PCIe\nИнтерфейс: wlp1s0")
reg_gnode("wifi_ant", "Wi-Fi Antenna", "#00f0ff", 13, false, {-0.1, -0.5, -0.1, 0.1, 0.5, 0.1})

reg_gnode("bus_x", "Data Bus X", "#00f0ff", 11, false, {-0.5, -0.45, -0.07, 0.5, -0.32, 0.07})
reg_gnode("bus_z", "Data Bus Z", "#ff00aa", 11, false, {-0.07, -0.45, -0.5, 0.07, -0.32, 0.5})
reg_gnode("kern_sched", "Kernel: CFS Scheduler", "#ff2a55", 8)
reg_gnode("kern_mmu", "Kernel: MMU", "#00ff88", 8)
reg_gnode("kern_vfs", "Kernel: VFS", "#00aaff", 8)
reg_gnode("kern_net", "Kernel: Net Stack (wlp1s0)", "#bd00ff", 8)
reg_gnode("ring_barrier", "Ring 3 <-> Ring 0 Barrier", "#00f0ff", 5, true)
reg_gnode("user_floor", "User Space (Ring 3)", "#1a1a2e", 4)

minetest.register_node("linux_kernel_3d:bios_boot_btn", {
    description = "POST Boot Button (BIOS -> GRUB -> Kernel)",
    tiles = {"default_obsidian.png^(default_mese_block.png^[colorize:#ffcc00:230)"},
    light_source = 14,
    groups = {cracky = 2},
    on_rightclick = function(_, _, clicker)
        local pname = clicker:get_player_name()
        minetest.chat_send_player(pname, c_gold("[0.0s AMI BIOS] ") .. "POST пройден! Intel N95 + 16GB DDR4 OK.")
        for _ = 1, 16 do
            minetest.add_particle({
                pos = {x = math.random(-3, 3), y = 3.5, z = math.random(-3, 3)},
                velocity = {x = 0, y = 7.5, z = 0},
                expirationtime = 4.2,
                size = 2.6,
                texture = "default_steel_block.png^[colorize:#ffcc00:240",
                glow = 14,
            })
        end
        minetest.after(1.2, function()
            minetest.chat_send_player(pname, c_cyan("[1.2s GRUB2] ") .. "Загрузка ядра Linux и монтирование SATA AHCI...")
        end)
        minetest.after(2.5, function()
            minetest.chat_send_player(pname, c_lime("[2.5s PID 1] ") .. "Запущен systemd! Debian 13 готов.")
        end)
    end,
})

minetest.register_entity("linux_kernel_3d:net_hud", {
    initial_properties = {
        visual = "sprite",
        textures = {"default_meselamp.png"},
        visual_size = {x = 0.4, y = 0.4},
        glow = 14,
        physical = false,
        pointable = false, static_save = false,
    },
})

local function build_full_rig(origin)
    local ox, oy, oz = origin.x, origin.y, origin.z
    for x = -15, 15 do
        for y = -8, 26 do
            for z = -15, 15 do
                minetest.set_node({x = ox + x, y = oy + y, z = oz + z}, {name = "air"})
            end
        end
    end

    for x = -8, 8 do
        for z = -8, 8 do
            minetest.set_node({x = ox + x, y = oy - 8, z = oz + z}, {name = "linux_kernel_3d:bios_pcb"})
        end
    end
    for x = -2, 2 do
        for z = -2, 2 do
            minetest.set_node({x = ox + x, y = oy - 7, z = oz + z}, {name = "linux_kernel_3d:bios_chip"})
        end
    end
    minetest.set_node({x = ox, y = oy - 7, z = oz - 5}, {name = "linux_kernel_3d:efi_gpt"})
    minetest.set_node({x = ox, y = oy - 7, z = oz - 6}, {name = "linux_kernel_3d:bios_boot_btn"})

    for x = -14, 14 do
        for z = -14, 14 do
            minetest.set_node({x = ox + x, y = oy, z = oz + z}, {name = "linux_kernel_3d:pcb_base"})
        end
    end
    for _, rz in ipairs({-3, -1, 1, 3}) do
        minetest.set_node({x = ox - 5, y = oy + 1, z = oz + rz}, {name = "linux_kernel_3d:cpu_core"})
        minetest.set_node({x = ox - 6, y = oy + 1, z = oz + rz}, {name = "linux_kernel_3d:cpu_l2"})
        minetest.set_node({x = ox - 5, y = oy + 2, z = oz + rz}, {name = "linux_kernel_3d:heatsink"})
    end
    for z = -3, 3 do
        minetest.set_node({x = ox - 3, y = oy + 1, z = oz + z}, {name = "linux_kernel_3d:cpu_l3"})
        minetest.set_node({x = ox - 7, y = oy + 1, z = oz + z}, {name = "linux_kernel_3d:gpu_uhd"})
    end
    for z = -5, 5 do
        minetest.set_node({x = ox + 7, y = oy + 1, z = oz + z}, {name = "linux_kernel_3d:ram_stick"})
        minetest.set_node({x = ox + 9, y = oy + 1, z = oz + z}, {name = "linux_kernel_3d:ram_stick"})
    end
    for _, rz in ipairs({-3, -1, 1, 3}) do
        for bx = -2, 6 do
            minetest.set_node({x = ox + bx, y = oy + 1, z = oz + rz}, {name = "linux_kernel_3d:bus_x"})
        end
    end

    for x = -4, -2 do minetest.set_node({x = ox + x, y = oy + 1, z = oz - 10}, {name = "linux_kernel_3d:pch_sata"}) end
    for x = -1, 1 do minetest.set_node({x = ox + x, y = oy + 1, z = oz - 10}, {name = "linux_kernel_3d:pch_usb"}) end
    for x = 2, 4 do minetest.set_node({x = ox + x, y = oy + 1, z = oz - 10}, {name = "linux_kernel_3d:pch_audio"}) end

    for x = -2, 2 do
        for z = 9, 11 do
            minetest.set_node({x = ox + x, y = oy + 1, z = oz + z}, {name = "linux_kernel_3d:wifi_chip"})
        end
    end
    minetest.set_node({x = ox - 2, y = oy + 2, z = oz + 13}, {name = "linux_kernel_3d:wifi_ant"})
    minetest.set_node({x = ox + 2, y = oy + 2, z = oz + 13}, {name = "linux_kernel_3d:wifi_ant"})
    for bz = -9, 8 do
        if math.abs(bz) > 3 then
            minetest.set_node({x = ox, y = oy + 1, z = oz + bz}, {name = "linux_kernel_3d:bus_z"})
        end
    end

    for x = -11, 11 do
        for z = -11, 11 do
            if math.abs(x) > 2 or math.abs(z) > 2 then
                local n = "linux_kernel_3d:kern_sched"
                if x >= 0 and z < 0 then n = "linux_kernel_3d:kern_mmu"
                elseif x < 0 and z >= 0 then n = "linux_kernel_3d:kern_vfs"
                elseif x >= 0 and z >= 0 then n = "linux_kernel_3d:kern_net" end
                minetest.set_node({x = ox + x, y = oy + 8, z = oz + z}, {name = n})
            end
        end
    end

    for x = -11, 11 do
        for z = -11, 11 do
            minetest.set_node({x = ox + x, y = oy + 15, z = oz + z}, {name = "linux_kernel_3d:ring_barrier"})
            if math.abs(x) > 3 or math.abs(z) > 3 then
                minetest.set_node({x = ox + x, y = oy + 16, z = oz + z}, {name = "linux_kernel_3d:user_floor"})
            end
        end
    end

    for _, y in ipairs({-7, 1, 9, 17, 25}) do
        minetest.set_node({x = ox + 10, y = oy + y, z = oz + 10}, {name = "linux_kernel_3d:teleporter", param2 = 2})
    end
end

minetest.register_chatcommand("kernel", {
    description = "Построить комплекс: AMI BIOS -> Intel N95 -> Kernel -> User Space",
    func = function(name)
        build_full_rig({x = 0, y = 10, z = 0})
        mod_storage:set_int("built", 1)
        local player = minetest.get_player_by_name(name)
        if player then player:set_pos({x = 0, y = 13, z = -13}) end
        return true, c_cyan("[HARDWARE & BIOS] ") .. c_lime("Плата Intel N95 + AMI BIOS + RTL8821CE построены!")
    end,
})

local modpath = minetest.get_modpath("linux_kernel_3d")
local load_probe = loadfile(modpath .. "/sys_probe.lua")
local sys_probe = load_probe and load_probe(ie)
local sys_info = sys_probe and sys_probe.collect() or {
    cpu_model = "Generic Linux CPU",
    ram_gb = 4,
    iface = "lo",
    gateway_ip = "127.0.0.1",
    local_ip = "127.0.0.1",
}

local load_pg = loadfile(modpath .. "/proc_graph.lua")
if load_pg then load_pg(ie, sys_info) end

local load_irq = loadfile(modpath .. "/irq_glitch.lua")
if load_irq then load_irq(ie, mod_storage, sys_info) end

local load_sec = loadfile(modpath .. "/net_sec_lab.lua")
if load_sec then load_sec(ie, mod_storage, sys_info) end

local load_net = loadfile(modpath .. "/net_topology.lua")
if load_net then load_net(ie, mod_storage, sys_info) end

local load_tp = loadfile(modpath .. "/teleports.lua")
if load_tp then load_tp(sys_info) end

minetest.register_chatcommand("clear_ents", {
    description = "Очистить все временные 3D-сущности мода в радиусе 120 блоков",
    func = function(_)
        local cnt = 0
        for _, obj in ipairs(minetest.get_objects_inside_radius({x = 0, y = 25, z = 40}, 120)) do
            if not obj:is_player() then
                obj:remove()
                cnt = cnt + 1
            end
        end
        return true, minetest.colorize("#39ff14", "[CLEANUP] Удалено временных объектов: " .. cnt)
    end,
})

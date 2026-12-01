local ie, mod_storage, sys_info = ...
sys_info = sys_info or {iface = "lo", gateway_ip = "127.0.0.1", local_ip = "127.0.0.1"}

local function c_cyan(t) return minetest.colorize("#00f0ff", t) end
local function c_lime(t) return minetest.colorize("#39ff14", t) end

local TEX_TX   = "default_steel_block.png^[colorize:#ff00aa:250"
local TEX_RX   = "default_steel_block.png^[colorize:#00f0ff:250"
local TEX_DOWN = "default_steel_block.png^[colorize:#ff2a55:245"

local function reg_net_node(name, desc, color, light, info)
    local tex = "default_obsidian.png^(default_glass.png^[colorize:" .. color .. ":215)"
    minetest.register_node("linux_kernel_3d:" .. name, {
        description = desc,
        tiles = {tex},
        light_source = light or 10,
        groups = {cracky = 3},
        on_construct = function(pos)
            if info then minetest.get_meta(pos):set_string("infotext", info) end
        end,
    })
end

reg_net_node("net_gw", "Gateway & DNS " .. sys_info.gateway_ip, "#00f0ff", 13,
    "Шлюз и DNS: " .. sys_info.gateway_ip .. "\nNAT-трансляция для " .. sys_info.local_ip)
reg_net_node("net_isp", "Carrier / ISP Core (CGNAT)", "#ffaa00", 12,
    "Ядро сети оператора связи\nМаршрутизация в магистральный Интернет")
reg_net_node("net_dns", "Upstream DNS Resolver (Port 53)", "#39ff14", 12,
    "Внешний DNS-резолвер (Port 53)")
reg_net_node("net_wan", "Global Internet / TLS Server (443)", "#bd00ff", 14,
    "Внешний Интернет (HTTPS/QUIC :443)")
reg_net_node("net_bridge", "Network Link Bridge", "#16213e", 6)

minetest.register_chatcommand("net_map", {
    description = "Построить соседние сетевые сооружения",
    func = function(name)
        for x = -6, 6 do
            for y = 9, 22 do
                for z = 15, 84 do
                    if not (x == 2 and y == 11 and z == 22) then
                        minetest.set_node({x = x, y = y, z = z}, {name = "air"})
                    end
                end
            end
        end
        for z = 15, 80 do
            for x = -1, 1 do
                minetest.set_node({x = x, y = 10, z = z}, {name = "linux_kernel_3d:net_bridge"})
            end
        end
        local towers = {
            {z = 26, node = "linux_kernel_3d:net_gw",  h = 7, w = 3},
            {z = 44, node = "linux_kernel_3d:net_isp", h = 9, w = 3},
            {z = 62, node = "linux_kernel_3d:net_dns", h = 8, w = 2},
            {z = 80, node = "linux_kernel_3d:net_wan", h = 11, w = 4},
        }
        for _, t in ipairs(towers) do
            for x = -t.w, t.w do
                for z = t.z - t.w, t.z + t.w do
                    for y = 11, 11 + t.h do
                        if math.abs(x) == t.w or math.abs(z - t.z) == t.w or y == 11 + t.h then
                            minetest.set_node({x = x, y = y, z = z}, {name = t.node})
                        end
                    end
                end
            end
        end
        mod_storage:set_int("net_built", 1)
        local p = minetest.get_player_by_name(name)
        if p then p:set_pos({x = -5, y = 14, z = 20}) end
        return true, c_cyan("[NETWORK TOPOLOGY] ")
            .. c_lime("Построены 4 башни: " .. sys_info.gateway_ip .. " -> ISP -> DNS -> Internet!")
    end,
})

local prev_rx, prev_tx = 0, 0
local link_hud = nil
local iface_pattern = "^%s*" .. sys_info.iface:gsub("([%-%.%+%[%]%(%)%$%^%%%?%*])", "%%%1") .. ":%s*(.+)"

local function get_iface_state()
    if not ie then return "unknown", 0, 0 end
    local state = "down"
    local fs = ie.io.open("/sys/class/net/" .. sys_info.iface .. "/operstate", "r")
    if fs then
        state = (fs:read("*l") or "down"):gsub("%s+", "")
        fs:close()
    end
    local drx, dtx = 0, 0
    local fn = ie.io.open("/proc/net/dev", "r")
    if fn then
        for line in fn:lines() do
            local payload = line:match(iface_pattern)
            if payload then
                local idx, rxb, txb = 0, 0, 0
                for n in payload:gmatch("(%d+)") do
                    idx = idx + 1
                    if idx == 1 then rxb = tonumber(n) or 0 end
                    if idx == 9 then txb = tonumber(n) or 0 end
                end
                if prev_rx > 0 then
                    drx = math.max(0, rxb - prev_rx)
                    dtx = math.max(0, txb - prev_tx)
                end
                prev_rx, prev_tx = rxb, txb
                break
            end
        end
        fn:close()
    end
    return state, drx, dtx
end

local net_timer = 0
minetest.register_globalstep(function(dtime)
    net_timer = net_timer + dtime
    if net_timer >= 1.0 then
        net_timer = 0
        if mod_storage:get_int("net_built") ~= 1 then return end

        local state, drx, dtx = get_iface_state()
        if not link_hud or not link_hud:get_pos() then
            link_hud = minetest.add_entity({x = 0, y = 16, z = 20}, "linux_kernel_3d:net_hud")
        end
        if link_hud and link_hud:get_pos() then
            link_hud:set_properties({
                nametag = (state == "up")
                    and string.format("LINK UP [%s]: %s <===> %s", sys_info.iface, sys_info.local_ip, sys_info.gateway_ip)
                    or  string.format("LINK DOWN [%s]: %s UNREACHABLE", sys_info.iface, sys_info.gateway_ip),
                nametag_color = (state == "up") and "#39ff14" or "#ff2a55"
            })
        end

        if state ~= "up" then
            for _ = 1, 6 do
                minetest.add_particle({
                    pos = {x = (math.random()-0.5)*3, y = 11.5 + math.random()*3, z = 19},
                    velocity = {x = 0, y = 0.4, z = -2.0},
                    expirationtime = 0.8, size = 2.6,
                    texture = TEX_DOWN, glow = 14,
                })
            end
        elseif (drx + dtx) > 0 then
            local hops = {13, 26, 44, 62}
            for _, hz in ipairs(hops) do
                if dtx > 0 then
                    minetest.add_particle({
                        pos = {x = -0.6, y = 12.2, z = hz},
                        velocity = {x = 0, y = 0.1, z = 17.5},
                        expirationtime = 1.05, size = 2.8,
                        texture = TEX_TX, glow = 14,
                    })
                end
                if drx > 0 then
                    minetest.add_particle({
                        pos = {x = 0.6, y = 12.8, z = hz + 18},
                        velocity = {x = 0, y = -0.1, z = -17.5},
                        expirationtime = 1.05, size = 2.8,
                        texture = TEX_RX, glow = 14,
                    })
                end
            end
        end
    end
end)

local ie, mod_storage, sys_info = ...
sys_info = sys_info or {cpu_model = "Generic Linux CPU", iface = "lo"}

local function c_cyan(t) return minetest.colorize("#00f0ff", t) end
local function c_red(t)  return minetest.colorize("#ff2a55", t) end
local function c_gold(t) return minetest.colorize("#ffcc00", t) end

local TEX_RX  = "default_steel_block.png^[colorize:#00f0ff:250"
local TEX_TX  = "default_steel_block.png^[colorize:#ff00aa:250"
local TEX_BUS = "default_steel_block.png^[colorize:#00ff88:240"

local GLITCH_TEX = {
    ["#ff2a55"] = "default_steel_block.png^[colorize:#ff2a55:240",
    ["#ff00aa"] = "default_steel_block.png^[colorize:#ff00aa:240",
    ["#ffcc00"] = "default_steel_block.png^[colorize:#ffcc00:240",
    ["#00f0ff"] = "default_steel_block.png^[colorize:#00f0ff:240",
    ["#bd00ff"] = "default_steel_block.png^[colorize:#bd00ff:240",
    ["#39ff14"] = "default_steel_block.png^[colorize:#39ff14:240",
}

local prev_net = {rx_b = 0, tx_b = 0, rx_p = 0, tx_p = 0}
local prev_cpu = {idle = 0, total = 0}
local net_hud_obj = nil
local storm_announced = false
local iface_pattern = "^%s*" .. sys_info.iface:gsub("([%-%.%+%[%]%(%)%$%^%%%?%*])", "%%%1") .. ":%s*(.+)"

local function read_net_dev()
    if not ie then return {rx_kb = 0, tx_kb = 0, rx_pkts = 0, tx_pkts = 0} end
    local f = ie.io.open("/proc/net/dev", "r")
    if not f then return {rx_kb = 0, tx_kb = 0, rx_pkts = 0, tx_pkts = 0} end

    local res = {rx_kb = 0, tx_kb = 0, rx_pkts = 0, tx_pkts = 0}
    for line in f:lines() do
        local payload = line:match(iface_pattern)
        if payload then
            local nums = {}
            for n in payload:gmatch("(%d+)") do
                table.insert(nums, tonumber(n))
            end
            local rxb = nums[1] or 0
            local rxp = nums[2] or 0
            local txb = nums[9] or 0
            local txp = nums[10] or 0
            if prev_net.rx_b > 0 then
                res.rx_kb = math.max(0, (rxb - prev_net.rx_b) / 1024)
                res.tx_kb = math.max(0, (txb - prev_net.tx_b) / 1024)
                res.rx_pkts = math.max(0, rxp - prev_net.rx_p)
                res.tx_pkts = math.max(0, txp - prev_net.tx_p)
            end
            prev_net = {rx_b = rxb, tx_b = txb, rx_p = rxp, tx_p = txp}
            break
        end
    end
    f:close()
    return res
end

local function render_wifi_streams(net)
    if not net_hud_obj or not net_hud_obj:get_pos() then
        net_hud_obj = minetest.add_entity({x = 0, y = 13.5, z = 10}, "linux_kernel_3d:net_hud")
    end
    if net_hud_obj and net_hud_obj:get_pos() then
        net_hud_obj:set_properties({
            nametag = string.format("NIC [%s]\nRX: %.1f KB/s (%d pkt) | TX: %.1f KB/s (%d pkt)",
                sys_info.iface, net.rx_kb, net.rx_pkts, net.tx_kb, net.tx_pkts),
            nametag_color = (net.rx_pkts + net.tx_pkts > 0) and "#00f0ff" or "#8888aa"
        })
    end

    if net.rx_pkts > 0 or net.rx_kb > 0 then
        local bursts = math.min(math.max(math.ceil(net.rx_pkts / 3), 4), 18)
        for i = 1, bursts do
            local ant_x = (i % 2 == 0) and -2 or 2
            minetest.add_particle({
                pos = {x = ant_x, y = 12.5, z = 16},
                velocity = {x = 0, y = -0.8, z = -6.5},
                expirationtime = 0.9, size = 3.0, texture = TEX_RX, glow = 14,
            })
            minetest.add_particle({
                pos = {x = (math.random()-0.5)*2, y = 11.5, z = 10},
                velocity = {x = 0, y = 14.0, z = -2.0},
                expirationtime = 1.7, size = 2.6, texture = TEX_RX, glow = 14,
            })
        end
    end

    if net.tx_pkts > 0 or net.tx_kb > 0 then
        local bursts = math.min(math.max(math.ceil(net.tx_pkts / 3), 4), 18)
        for i = 1, bursts do
            local ant_x = (i % 2 == 0) and 2 or -2
            minetest.add_particle({
                pos = {x = ant_x, y = 12.2, z = 10},
                velocity = {x = 0, y = 1.0, z = 7.5},
                expirationtime = 0.9, size = 3.0, texture = TEX_TX, glow = 14,
            })
        end
    end
end

local function read_cpu_usage()
    if not ie then return 0.1, 0.1 end
    local f = ie.io.open("/proc/stat", "r")
    local usage = 0.1
    if f then
        local line = f:read("*l")
        f:close()
        if line and line:match("^cpu%s+") then
            local vals = {}
            for v in line:gmatch("%d+") do table.insert(vals, tonumber(v)) end
            local idle = (vals[4] or 0) + (vals[5] or 0)
            local total = 0
            for _, v in ipairs(vals) do total = total + v end
            if prev_cpu.total > 0 and total > prev_cpu.total then
                usage = 1.0 - ((idle - prev_cpu.idle) / (total - prev_cpu.total))
            end
            prev_cpu = {idle = idle, total = total}
        end
    end
    local load1 = 0.1
    local fl = ie.io.open("/proc/loadavg", "r")
    if fl then
        load1 = tonumber((fl:read("*l") or ""):match("^(%d+%.%d+)")) or 0.1
        fl:close()
    end
    return math.max(0, math.min(usage, 1.0)), load1
end

local tick = 0
minetest.register_globalstep(function(dtime)
    tick = tick + dtime
    if tick >= 2.0 then
        tick = 0
        if mod_storage:get_int("built") ~= 1 then return end

        local net = read_net_dev()
        render_wifi_streams(net)

        local rz = ({-3, -1, 1, 3})[math.random(1, 4)]
        minetest.add_particle({
            pos = {x = -2, y = 11.2, z = rz},
            velocity = {x = 8.5, y = 0, z = 0},
            expirationtime = 1.0, size = 2.2, texture = TEX_BUS, glow = 14,
        })

        local cpu_pct, load1 = read_cpu_usage()
        local p_cnt = math.floor(cpu_pct * 45)
        if cpu_pct > 0.65 and not storm_announced then
            storm_announced = true
            minetest.chat_send_all(c_red("[GLITCH STORM] ")
                .. c_gold(string.format("%s: %d%% | LoadAvg: %.2f", sys_info.cpu_model, math.floor(cpu_pct*100), load1)))
        elseif cpu_pct < 0.45 then
            storm_announced = false
        end
        local cols = (cpu_pct > 0.65) and {"#ff2a55", "#ff00aa", "#ffcc00"} or {"#00f0ff", "#bd00ff", "#39ff14"}
        for _ = 1, p_cnt do
            local col = cols[math.random(1, #cols)]
            minetest.add_particle({
                pos = {x = math.random(-12, 12), y = math.random(11, 35), z = math.random(-12, 12)},
                velocity = {x = (math.random()-0.5)*10, y = (math.random()-0.5)*5, z = (math.random()-0.5)*10},
                expirationtime = 0.8,
                size = 1.5 + cpu_pct * 2.2,
                texture = GLITCH_TEX[col],
                glow = 14,
            })
        end
    end
end)

minetest.register_chatcommand("glitch_test", {
    description = "5-секундный тест нагрузки CPU",
    func = function(_)
        if not ie then return false, "Нет доступа к insecure_environment" end
        ie.os.execute("timeout -k 1s 5s sh -c 'yes > /dev/null & yes > /dev/null & yes > /dev/null & wait' &")
        return true, c_cyan("[GLITCH TEST] ")
            .. c_gold("Запущен 5-секундный стресс-импульс на " .. sys_info.cpu_model .. "!")
    end,
})

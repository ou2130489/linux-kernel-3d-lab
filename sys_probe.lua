local ie = ...

local M = {}

local function read_first_match(path, pattern)
    if not ie then return nil end
    local f = ie.io.open(path, "r")
    if not f then return nil end
    local found = nil
    for line in f:lines() do
        local m = line:match(pattern)
        if m then
            found = m
            break
        end
    end
    f:close()
    return found
end

local function hex_to_ip(hex_str)
    if not hex_str or #hex_str ~= 8 then return "0.0.0.0" end
    local b4 = tonumber(hex_str:sub(1, 2), 16) or 0
    local b3 = tonumber(hex_str:sub(3, 4), 16) or 0
    local b2 = tonumber(hex_str:sub(5, 6), 16) or 0
    local b1 = tonumber(hex_str:sub(7, 8), 16) or 0
    return string.format("%d.%d.%d.%d", b1, b2, b3, b4)
end

function M.collect()
    local info = {
        cpu_model = "Generic Linux CPU",
        ram_gb = 4,
        iface = "lo",
        gateway_ip = "127.0.0.1",
        local_ip = "127.0.0.1",
    }

    -- 1. Определяем модель CPU из /proc/cpuinfo
    local cpu = read_first_match("/proc/cpuinfo", "^model name%s*:%s*(.+)$")
    if cpu then
        info.cpu_model = cpu:gsub("%s+", " "):gsub("%(R%)", ""):gsub("%(TM%)", "")
    end

    -- 2. Определяем объем RAM из /proc/meminfo
    local mem_kb = read_first_match("/proc/meminfo", "^MemTotal:%s*(%d+)")
    if mem_kb then
        info.ram_gb = math.max(1, math.ceil(tonumber(mem_kb) / 1024 / 1024))
    end

    -- 3. Ищем активный интерфейс и шлюз по умолчанию (Destination == 00000000) в /proc/net/route
    if ie then
        local f = ie.io.open("/proc/net/route", "r")
        if f then
            local first = true
            for line in f:lines() do
                if first then
                    first = false
                else
                    local iface, dest, gw = line:match("^(%S+)%s+(%x+)%s+(%x+)")
                    if iface and dest == "00000000" then
                        info.iface = iface
                        info.gateway_ip = hex_to_ip(gw)
                        break
                    end
                end
            end
            f:close()
        end

        -- 4. Находим локальный IP этого интерфейса в /proc/net/fib_trie
        local ft = ie.io.open("/proc/net/fib_trie", "r")
        if ft then
            local prev_ip = nil
            for line in ft:lines() do
                local ip = line:match("|%-%-%s+(%d+%.%d+%.%d+%.%d+)")
                if ip and not ip:match("^127%.") and ip ~= "0.0.0.0" then
                    prev_ip = ip
                elseif prev_ip and line:match("/32 host LOCAL") then
                    info.local_ip = prev_ip
                    break
                end
            end
            ft:close()
        end
    end

    return info
end

return M

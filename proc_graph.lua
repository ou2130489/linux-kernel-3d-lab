local ie, sys_info = ...
sys_info = sys_info or {cpu_model = "Generic Linux CPU", ram_gb = 4}

local active_entities = {}
local proc_cache = {}

local function c_cyan(t) return minetest.colorize("#00f0ff", t) end
local function c_mag(t)  return minetest.colorize("#ff00aa", t) end
local function c_lime(t) return minetest.colorize("#39ff14", t) end
local function c_gold(t) return minetest.colorize("#ffcc00", t) end

local LINE_TEX = {
    ["#bd00ff"] = "default_steel_block.png^[colorize:#bd00ff:240",
    ["#00f0ff"] = "default_steel_block.png^[colorize:#00f0ff:240",
    ["#ff2a55"] = "default_steel_block.png^[colorize:#ff2a55:240",
    ["#ffaa00"] = "default_steel_block.png^[colorize:#ffaa00:240",
}

local NODE_TEX = {}
for col, _ in pairs(LINE_TEX) do
    local t = "default_obsidian.png^(default_glass.png^[colorize:" .. col .. ":220)"
    NODE_TEX[col] = {t, t, t, t, t, t}
end

local quotes = {
    "«Всё есть файл» — философия Unix и VFS ядра Linux.",
    "«Прозрачность важнее хитрости» — Эрик Рэймонд, Искусство программирования для Unix.",
    "«Делай одну вещь, но делай её хорошо» — Дуглас Макилрой.",
    "«Избегай привязки к сложным интерфейсам там, где достаточно текстового потока».",
    "«Ядро не доверяет User Space: каждый системный вызов проходит через границу колец»."
}

local function read_proc_entry(pid)
    if not ie then return nil end
    local f_stat = ie.io.open("/proc/" .. pid .. "/stat", "r")
    if not f_stat then return nil end
    local raw_stat = f_stat:read("*a")
    f_stat:close()
    if not raw_stat then return nil end

    local name, rest = raw_stat:match("^%d+%s+%((.-)%)%s+(.+)$")
    if not name or not rest then return nil end

    local fields = {}
    for w in rest:gmatch("%S+") do
        table.insert(fields, w)
    end

    local state = fields[1] or "S"
    local ppid = tonumber(fields[2]) or 0
    local threads = tonumber(fields[18]) or 1
    local rss_pages = tonumber(fields[22]) or 0
    local rss_mb = math.floor((rss_pages * 4096) / (1024 * 1024))

    local full_cmd = "[" .. name .. "]"
    local f_cmd = ie.io.open("/proc/" .. pid .. "/cmdline", "r")
    if f_cmd then
        local raw_cmd = (f_cmd:read("*a") or ""):gsub("%z", " ")
        f_cmd:close()
        if raw_cmd:match("%S") then
            full_cmd = raw_cmd
        end
    end

    return {
        pid = pid,
        ppid = ppid,
        name = name,
        state = state,
        rss_mb = rss_mb,
        threads = threads,
        cmd = full_cmd:sub(1, 140)
    }
end

local function scan_proc_tree()
    if not ie then return {}, "no_ie" end
    local all_procs = {}
    local ranked = {}

    local h_ls = ie.io.popen("ls -1 /proc 2>/dev/null")
    if not h_ls then return {}, "proc_open_fail" end
    for entry in h_ls:lines() do
        local pid = tonumber(entry)
        if pid then
            local p = read_proc_entry(pid)
            if p then
                all_procs[pid] = p
                table.insert(ranked, p)
            end
        end
    end
    h_ls:close()

    table.sort(ranked, function(a, b)
        if a.state == "R" and b.state ~= "R" then return true end
        if b.state == "R" and a.state ~= "R" then return false end
        return a.rss_mb > b.rss_mb
    end)

    local list = {}
    local limit = math.min(#ranked, 30)
    for i = 1, limit do
        local p = ranked[i]
        list[p.pid] = p
        local cur_ppid = p.ppid
        local guard = 0
        while cur_ppid > 0 and not list[cur_ppid] and all_procs[cur_ppid] and guard < 12 do
            list[cur_ppid] = all_procs[cur_ppid]
            cur_ppid = all_procs[cur_ppid].ppid
            guard = guard + 1
        end
    end

    local count = 0
    for _ in pairs(list) do count = count + 1 end
    return list, count
end

local function get_depth(pid, list, visited)
    visited = visited or {}
    if visited[pid] or not list[pid] or list[pid].ppid == 0 then return 0 end
    visited[pid] = true
    return 1 + get_depth(list[pid].ppid, list, visited)
end

local function draw_thin_line(p1, p2, color)
    local dx, dy, dz = p2.x - p1.x, p2.y - p1.y, p2.z - p1.z
    local dist = math.sqrt(dx * dx + dy * dy + dz * dz)
    local steps = math.min(math.max(math.floor(dist * 1.2), 5), 22)
    local tex = LINE_TEX[color] or LINE_TEX["#00f0ff"]
    local inv_steps = 1.0 / steps

    for i = 1, steps - 1 do
        local t = i * inv_steps
        minetest.add_particle({
            pos = {x = p1.x + dx * t, y = p1.y + dy * t, z = p1.z + dz * t},
            expirationtime = 3.9,
            size = 0.75,
            texture = tex,
            glow = 14,
        })
    end
end

minetest.register_entity("linux_kernel_3d:proc_node", {
    initial_properties = {
        visual = "cube",
        textures = NODE_TEX["#00f0ff"],
        visual_size = {x = 0.65, y = 0.65, z = 0.65},
        physical = false,
        pointable = true,
        static_save = false,
        glow = 13,
    },
    pid = 0,
    on_rightclick = function(self, clicker)
        local p = proc_cache[self.pid]
        if not p then return end
        local parent = proc_cache[p.ppid]
        local parent_name = parent and (parent.name .. " (PID " .. p.ppid .. ")") or ("PID " .. p.ppid)
        local hw_target = (p.state == "R") and (sys_info.cpu_model .. " Core (Активное исполнение)")
            or ((p.state == "D") and "Block Storage I/O (Ожидание ввода-вывода)"
                or (sys_info.ram_gb .. "GB RAM (Страницы памяти в ОЗУ)"))
        local q = quotes[(p.pid % #quotes) + 1]

        local fs = "size[8.6,7.2]" ..
            "bgcolor[#050811f2;true]" ..
            "label[0.3,0.2;" .. c_cyan("GLITCH INSPECTOR // ПРОЦЕСС LINUX (READ-ONLY)") .. "]" ..
            "box[0.3,0.65;8.0,0.04;#ff00aa]" ..
            "label[0.3,0.85;Процесс: " .. c_lime(minetest.formspec_escape(p.name)) .. "  (PID: " .. p.pid .. ")]" ..
            "label[0.3,1.35;Состояние: " .. p.state .. "  |  Потоки: " .. p.threads .. "  |  RAM (RSS): " .. p.rss_mb .. " МБ]" ..
            "label[0.3,1.85;Родитель (PPID): " .. minetest.formspec_escape(parent_name) .. "]" ..
            "label[0.3,2.35;Аппаратный канал (Ring 0): " .. c_gold(hw_target) .. "]" ..
            "textarea[0.6,3.0;7.8,2.2;cmd;Командная строка (/proc/" .. p.pid .. "/cmdline):;" .. minetest.formspec_escape(p.cmd) .. "]" ..
            "label[0.3,5.4;" .. c_mag(minetest.formspec_escape(q)) .. "]" ..
            "button_exit[3.1,6.2;2.4,0.7;close;Закрыть]"
        minetest.show_formspec(clicker:get_player_name(), "linux_kernel_3d:proc_info", fs)
    end,
})

local function update_3d_graph()
    local list, status = scan_proc_tree()
    proc_cache = list
    local origin = {x = 0, y = 36, z = 0}
    local level_counters = {}
    local positions = {}

    for pid, _ in pairs(list) do
        local depth = math.min(get_depth(pid, list), 6)
        level_counters[depth] = (level_counters[depth] or 0) + 1
        local idx = level_counters[depth]
        local angle = idx * 0.78
        local radius = 2.2 + depth * 2.0
        positions[pid] = {
            x = origin.x + math.cos(angle) * radius,
            y = origin.y + depth * 2.0,
            z = origin.z + math.sin(angle) * radius
        }
    end

    for pid, ent in pairs(active_entities) do
        if not list[pid] or not ent:get_pos() then
            if ent:get_pos() then ent:remove() end
            active_entities[pid] = nil
        end
    end

    for pid, p in pairs(list) do
        local pos = positions[pid]
        local ent = active_entities[pid]
        if not ent or not ent:get_pos() then
            ent = minetest.add_entity(pos, "linux_kernel_3d:proc_node")
            if ent then
                ent:get_luaentity().pid = pid
                active_entities[pid] = ent
            end
        else
            ent:move_to(pos)
        end

        if ent and ent:get_pos() then
            local scale = math.min(0.45 + (p.rss_mb / 550), 1.5)
            local color = "#00f0ff"
            local hw_pos = {x = 6, y = 11, z = ({-3, -1, 1, 3})[(pid % 4) + 1]}

            if p.state == "R" then
                color = "#ff2a55"
                hw_pos = {x = -6, y = 11, z = ({-3, -1, 1, 3})[(pid % 4) + 1]}
            elseif p.state == "D" then
                color = "#ffaa00"
                hw_pos = {x = 0, y = 11, z = -6}
            end

            ent:set_properties({
                visual_size = {x = scale, y = scale, z = scale},
                textures = NODE_TEX[color],
                nametag = p.name .. " [" .. pid .. "] " .. p.rss_mb .. "MB",
                nametag_color = color
            })

            if positions[p.ppid] then
                draw_thin_line(pos, positions[p.ppid], "#bd00ff")
            end

            if p.state == "R" or p.state == "D" or p.rss_mb > 40 then
                draw_thin_line(pos, hw_pos, color)
            end
        end
    end
    return status
end

local graph_timer = 0
minetest.register_globalstep(function(dtime)
    graph_timer = graph_timer + dtime
    if graph_timer >= 4 then
        graph_timer = 0
        update_3d_graph()
    end
end)

minetest.register_chatcommand("htop3d", {
    description = "Открыть Glitch 3D-диспетчер с нитями связей сквозь кольца до железа",
    func = function(name)
        for x = -10, 10 do
            for z = -10, 10 do
                minetest.set_node({x = x, y = 34, z = z}, {name = "linux_kernel_3d:ring_barrier"})
            end
        end
        local status = update_3d_graph()
        local player = minetest.get_player_by_name(name)
        if player then player:set_pos({x = 0, y = 35.5, z = -8}) end
        return true, c_cyan("[GLITCH HTOP-3D] ") .. c_lime("Активных процессов: " .. tostring(status) .. ". ")
            .. c_mag("Тонкие нити связывают User Space с железом " .. sys_info.cpu_model .. " сквозь все кольца!")
    end,
})

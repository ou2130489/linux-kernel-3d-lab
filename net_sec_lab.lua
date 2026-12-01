local ie, mod_storage = ...

local function c_cyan(t) return minetest.colorize("#00f0ff", t) end
local function c_lime(t) return minetest.colorize("#39ff14", t) end
local function c_gold(t) return minetest.colorize("#ffcc00", t) end
local function c_red(t)  return minetest.colorize("#ff2a55", t) end

local socket_entities = {}
local active_spawners = {}

local attacks = {
    syn_flood = {
        title = "SYN Flood (DDoS на TCP :443)",
        color = "#ff2a55",
        desc = "АТАКА: Шквал полуоткрытых TCP SYN-пакетов с башни Internet. Очередь syn backlog в ядре переполнена!",
        hint = "РЕШЕНИЕ: Включите TCP SYN Cookies (sysctl -w net.ipv4.tcp_syncookies=1) и лимит скорости в nftables.",
        fix_id = "fix_syn",
        fix_label = "Защита: Включить TCP SYN Cookies + nftables limit",
        fixed_msg = "ОТБИТО! Активирован tcp_syncookies=1: ядро не тратит память на полуоткрытые соединения."
    },
    dns_spoof = {
        title = "DNS Spoofing (Подмена кэша :53)",
        color = "#ffcc00",
        desc = "АТАКА: Отравление UDP-ответов DNS между 192.168.40.159 и сервером DNS! Подмена IP-адресов доменов.",
        hint = "РЕШЕНИЕ: Активируйте криптографическую проверку DNSSEC и шифрованный транспорт DoT/DoH.",
        fix_id = "fix_dns",
        fix_label = "Защита: Включить DNSSEC + DNS-over-TLS",
        fixed_msg = "ОТБИТО! Включён DNSSEC и шифрование запросов: поддельные ответы без подписи отбрасываются."
    },
    port_scan = {
        title = "Nmap Port Scan (Разведка портов)",
        color = "#ff00aa",
        desc = "АТАКА: Внешний сканер перебирает открытые порты вашей карты Realtek RTL8821CE (22, 80, 443, 8080).",
        hint = "РЕШЕНИЕ: Включите политику по умолчанию DROP в фаерволе ядра (nftables input policy drop).",
        fix_id = "fix_scan",
        fix_label = "Защита: nftables Default DROP + Stealth Mode",
        fixed_msg = "ОТБИТО! Фаервол Netfilter переведён в режим DROP для непрошеных входящих пакетов."
    },
    arp_mitm = {
        title = "ARP Spoofing (MITM на шлюзе 192.168.40.159)",
        color = "#ff6600",
        desc = "АТАКА: Ложные ARP-ответы в локальной Wi-Fi сети! Злоумышленник подменяет MAC-адрес шлюза 192.168.40.159.",
        hint = "РЕШЕНИЕ: Закрепите статическую ARP-запись шлюза (ip neigh replace ... nud permanent) и TLS.",
        fix_id = "fix_arp",
        fix_label = "Защита: Static ARP Entry + Принудительный TLS",
        fixed_msg = "ОТБИТО! MAC-адрес шлюза 192.168.40.159 зафиксирован в таблице соседей ядра (permanent)."
    }
}

local function decode_hex_addr(hex_str)
    local ip_hex, port_hex = hex_str:match("^(%x+):(%x+)$")
    if not ip_hex or #ip_hex ~= 8 then return nil, nil end
    local b4 = tonumber(ip_hex:sub(1, 2), 16)
    local b3 = tonumber(ip_hex:sub(3, 4), 16)
    local b2 = tonumber(ip_hex:sub(5, 6), 16)
    local b1 = tonumber(ip_hex:sub(7, 8), 16)
    local port = tonumber(port_hex, 16)
    local ip = string.format("%d.%d.%d.%d", b1, b2, b3, b4)
    return ip, port
end

local function detect_proto(proto, port)
    if port == 443 then return (proto == "UDP") and "QUIC / HTTP3 (:443)" or "HTTPS / TLS (:443)"
    elseif port == 80 then return "HTTP (:80)"
    elseif port == 53 then return "DNS (:53)"
    elseif port == 22 then return "SSH (:22)"
    end
    return proto .. " (:" .. tostring(port) .. ")"
end

local function get_live_sockets()
    if not ie then return {} end
    local list = {}
    local files = {
        {path = "/proc/net/tcp", proto = "TCP", est_state = "01"},
        {path = "/proc/net/udp", proto = "UDP", est_state = "01"}
    }
    for _, src in ipairs(files) do
        local f = ie.io.open(src.path, "r")
        if f then
            local first = true
            for line in f:lines() do
                if first then
                    first = false
                else
                    local _, rem_hex, st = line:match("^%s*%d+:%s+(%x+:%x+)%s+(%x+:%x+)%s+(%x+)")
                    if rem_hex and st == src.est_state then
                        local ip, port = decode_hex_addr(rem_hex)
                        if ip and port and port > 0 and ip ~= "0.0.0.0" and not ip:match("^127%.") then
                            table.insert(list, {
                                proto = src.proto,
                                label = detect_proto(src.proto, port),
                                peer = ip .. ":" .. port,
                                port = port
                            })
                            if #list >= 10 then break end
                        end
                    end
                end
            end
            f:close()
        end
        if #list >= 10 then break end
    end
    return list
end

minetest.register_entity("linux_kernel_3d:port_beacon", {
    initial_properties = {
        visual = "cube",
        textures = {
            "default_obsidian.png^(default_glass.png^[colorize:#00f0ff:220)",
            "default_obsidian.png^(default_glass.png^[colorize:#00f0ff:220)",
            "default_obsidian.png^(default_glass.png^[colorize:#00f0ff:220)",
            "default_obsidian.png^(default_glass.png^[colorize:#00f0ff:220)",
            "default_obsidian.png^(default_glass.png^[colorize:#00f0ff:220)",
            "default_obsidian.png^(default_glass.png^[colorize:#00f0ff:220)"
        },
        visual_size = {x = 0.85, y = 0.85, z = 0.85},
        physical = false,
        pointable = true,
        static_save = false,
        glow = 14,
    },
    info_text = "",
    on_rightclick = function(self, clicker)
        if self.info_text ~= "" then
            minetest.chat_send_player(clicker:get_player_name(), c_cyan("[KERNEL SOCKET] ") .. self.info_text)
        end
    end,
})

local function update_socket_beacons()
    if mod_storage:get_int("net_built") ~= 1 then return end
    local sockets = get_live_sockets()
    for _, ent in ipairs(socket_entities) do
        if ent and ent:get_pos() then ent:remove() end
    end
    socket_entities = {}

    if #sockets == 0 then
        local ent = minetest.add_entity({x = 0, y = 24.5, z = 80}, "linux_kernel_3d:port_beacon")
        if ent then
            ent:set_properties({nametag = "Ожидание внешних соединений (/proc/net/tcp)", nametag_color = "#8888aa"})
            table.insert(socket_entities, ent)
        end
        return
    end

    for idx, s in ipairs(sockets) do
        local angle = (idx - 1) * (2 * math.pi / #sockets)
        local pos = {x = math.cos(angle) * 3.2, y = 24.5 + (idx % 2) * 1.4, z = 80 + math.sin(angle) * 3.2}
        local col = (s.port == 443) and ((s.proto == "UDP") and "#ff00aa" or "#39ff14") or "#00f0ff"
        local ent = minetest.add_entity(pos, "linux_kernel_3d:port_beacon")
        if ent then
            local tex = "default_obsidian.png^(default_glass.png^[colorize:" .. col .. ":230)"
            ent:set_properties({textures = {tex, tex, tex, tex, tex, tex}, nametag = s.label .. "\n-> " .. s.peer, nametag_color = col})
            ent:get_luaentity().info_text = s.label .. " | Удалённый узел: " .. s.peer
            table.insert(socket_entities, ent)
        end
    end
end

local function sync_attack_spawner(cur_atk)
    for id, sp_id in pairs(active_spawners) do
        if id ~= cur_atk then
            minetest.delete_particlespawner(sp_id)
            active_spawners[id] = nil
        end
    end
    if cur_atk == "" or active_spawners[cur_atk] then return end
    local a = attacks[cur_atk]
    if not a then return end

    local tex = "default_steel_block.png^[colorize:" .. a.color .. ":250"
    local def = {
        amount = 28, time = 0,
        minexptime = 1.0, maxexptime = 2.0,
        minsize = 2.4, maxsize = 3.4,
        texture = tex, glow = 14,
    }

    if cur_atk == "syn_flood" then
        def.minpos = {x = -2.5, y = 12, z = 78}
        def.maxpos = {x = 2.5, y = 15, z = 80}
        def.minvel = {x = 0, y = -0.2, z = -34}
        def.maxvel = {x = 0, y = 0.2, z = -38}
    elseif cur_atk == "dns_spoof" then
        def.minpos = {x = -3.5, y = 11, z = 23}
        def.maxpos = {x = 3.5, y = 18, z = 29}
        def.minvel = {x = -2, y = 1.5, z = -2}
        def.maxvel = {x = 2, y = 3.5, z = 2}
    elseif cur_atk == "port_scan" then
        def.minpos = {x = -8, y = 11, z = 18}
        def.maxpos = {x = 8, y = 16, z = 19}
        def.minvel = {x = 0, y = 0, z = -8}
        def.maxvel = {x = 0, y = 0, z = -10}
    elseif cur_atk == "arp_mitm" then
        def.minpos = {x = -2, y = 11, z = 18}
        def.maxpos = {x = 2, y = 15, z = 21}
        def.minvel = {x = -3, y = 1, z = -2}
        def.maxvel = {x = 3, y = 3, z = 2}
    end
    active_spawners[cur_atk] = minetest.add_particlespawner(def)
end

local function show_admin_console(pname, output_text)
    local lab_on = (mod_storage:get_int("sec_lab_active") == 1)
    local cur_atk = mod_storage:get_string("active_attack")
    local atk = attacks[cur_atk]

    local status_lbl = lab_on and c_red("КИБЕРПОЛИГОН АТАК: АКТИВЕН") or c_lime("КИБЕРПОЛИГОН АТАК: ВЫКЛЮЧЕН (Штатный режим)")
    if atk then status_lbl = c_red("ВНИМАНИЕ! ИДЁТ АТАКА: " .. atk.title) end

    local out = output_text or (atk and (atk.desc .. "\n\n" .. atk.hint) or "Выберите утилиту диагностики слева или включите Киберполигон.")

    local fs = "size[12.2,9.0]" ..
        "bgcolor[#060b16f5;true]" ..
        "label[0.3,0.2;" .. c_cyan("NET-SEC & SYSADMIN CONSOLE // DEBIAN 13 (wlp1s0)") .. "]" ..
        "label[0.3,0.6;" .. status_lbl .. "]" ..
        "box[0.3,1.0;11.6,0.04;#00f0ff]" ..
        "button[0.3,1.2;3.4,0.65;btn_ss;Сокеты (ss -tunap)]" ..
        "button[0.3,1.9;3.4,0.65;btn_ports;Открытые порты (-tulpn)]" ..
        "button[0.3,2.6;3.4,0.65;btn_route;Маршруты (ip route)]" ..
        "button[0.3,3.3;3.4,0.65;btn_dns;DNS и ARP (ip neigh)]" ..
        "button[0.3,4.0;3.4,0.65;btn_toggle_lab;" .. (lab_on and "Выключить полигон атак" or "Включить полигон атак") .. "]"

    if lab_on then
        fs = fs ..
            "label[0.3,4.85;" .. c_gold("СЦЕНАРИИ СЕТЕВЫХ АТАК:") .. "]" ..
            "button[0.3,5.25;3.4,0.65;atk_syn;1. SYN Flood (DDoS)]" ..
            "button[0.3,5.95;3.4,0.65;atk_dns;2. DNS Spoofing (:53)]" ..
            "button[0.3,6.65;3.4,0.65;atk_scan;3. Nmap Port Scan]" ..
            "button[0.3,7.35;3.4,0.65;atk_arp;4. ARP Spoofing (MITM)]"
    end

    fs = fs .. "textarea[4.1,1.2;7.8,6.2;console_out;Журнал диагностики и анализа угроз:;" .. minetest.formspec_escape(out) .. "]"
    if atk then
        fs = fs .. string.format("button[4.1,7.6;7.8,0.75;%s;%s]", atk.fix_id, atk.fix_label)
    else
        fs = fs .. "button_exit[9.4,7.8;2.5,0.7;close;Закрыть]"
    end
    minetest.show_formspec(pname, "linux_kernel_3d:admin_console", fs)
end

minetest.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= "linux_kernel_3d:admin_console" then return end
    local pname = player:get_player_name()

    if fields.btn_toggle_lab then
        local cur = mod_storage:get_int("sec_lab_active")
        local next_st = (cur == 1) and 0 or 1
        mod_storage:set_int("sec_lab_active", next_st)
        if next_st == 0 then
            mod_storage:set_string("active_attack", "")
            sync_attack_spawner("")
        end
        show_admin_console(pname)
        return
    end

    local atk_map = {atk_syn = "syn_flood", atk_dns = "dns_spoof", atk_scan = "port_scan", atk_arp = "arp_mitm"}
    for btn, key in pairs(atk_map) do
        if fields[btn] then
            mod_storage:set_string("active_attack", key)
            sync_attack_spawner(key)
            minetest.chat_send_all(c_red("[SECURITY ALERT] ") .. c_gold("Запущена атака: " .. attacks[key].title))
            minetest.chat_send_player(pname, c_cyan("[ПОДСКАЗКА] ")
             .. attacks[key].hint .. " (Вернитесь к зелёному терминалу и нажмите ПКМ для устранения)")
            minetest.close_formspec(pname, "linux_kernel_3d:admin_console")
            return
        end
    end

    for _, a in pairs(attacks) do
        if fields[a.fix_id] then
            mod_storage:set_string("active_attack", "")
            sync_attack_spawner("")
            minetest.chat_send_all(c_lime("[SEC-OPS MITIGATED] ") .. a.fixed_msg)
            show_admin_console(pname, a.fixed_msg)
            return
        end
    end

    if not ie then return end
    local cmd = nil
    if fields.btn_ss then cmd = "ss -tunap 2>/dev/null | head -n 22"
    elseif fields.btn_ports then cmd = "ss -tulpn 2>/dev/null"
    elseif fields.btn_route then cmd = "ip -4 addr show wlp1s0; echo '--- ROUTES ---'; ip route show"
    elseif fields.btn_dns then cmd = "cat /etc/resolv.conf; echo '--- ARP TABLE ---'; ip neigh show" end

    if cmd then
        local h = ie.io.popen(cmd)
        local res = h and h:read("*a") or "Ошибка чтения."
        if h then h:close() end
        show_admin_console(pname, res)
    end
end)

minetest.register_node("linux_kernel_3d:secops_terminal", {
    description = "Терминал сетевой безопасности и администрирования (ПКМ)",
    tiles = {"default_obsidian.png^(default_mese_block.png^[colorize:#39ff14:225)"},
    light_source = 14,
    groups = {cracky = 2},
    on_rightclick = function(_, _, clicker)
        show_admin_console(clicker:get_player_name())
    end,
})

local sock_timer = 0
minetest.register_globalstep(function(dtime)
    sock_timer = sock_timer + dtime
    if sock_timer >= 4.0 then
        sock_timer = 0
        update_socket_beacons()
    end
end)

minetest.register_chatcommand("sec_lab", {
    description = "Установить Пульт Сисадмина и телепортироваться к нему",
    func = function(name)
        minetest.set_node({x = 2, y = 11, z = 22}, {name = "linux_kernel_3d:secops_terminal"})
        minetest.set_node({x = -2, y = 11, z = 22}, {name = "linux_kernel_3d:teleporter"})
        minetest.set_node({x = 0, y = 11, z = 75}, {name = "linux_kernel_3d:teleporter"})
        update_socket_beacons()
        sync_attack_spawner(mod_storage:get_string("active_attack"))
        local p = minetest.get_player_by_name(name)
        if p then p:set_pos({x = 2, y = 12, z = 19}) end
        return true, c_cyan("[SEC-OPS LAB] ") .. c_lime("Пульт Сисадмина установлен! Нажмите ПКМ на зелёный терминал.")
    end,
})

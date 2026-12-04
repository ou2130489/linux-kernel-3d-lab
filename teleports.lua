local sys_info = ...
sys_info = sys_info or {gateway_ip = "127.0.0.1"}

local function c_cyan(t) return minetest.colorize("#00f0ff", t) end
local function c_lime(t) return minetest.colorize("#39ff14", t) end

local destinations = {
    {id = "tp_bios", label = "Этаж 0: AMI BIOS / UEFI (Y=3)",         pos = {x = 0, y = 4, z = -4}},
    {id = "tp_hw",   label = "Этаж 1: Плата & Сетевой чип (Y=11)",    pos = {x = 0, y = 12, z = -12}},
    {id = "tp_kern", label = "Этаж 2: Kernel Space Ring 0 (Y=19)",     pos = {x = 0, y = 20, z = -9}},
    {id = "tp_user", label = "Этаж 3: User Space Ring 3 (Y=27)",       pos = {x = 0, y = 28, z = -9}},
    {id = "tp_htop", label = "Этаж 4: 3D-Диспетчер задач (Y=35)",      pos = {x = 0, y = 36, z = -8}},
    {id = "tp_gw",   label = "Сеть: Шлюз " .. sys_info.gateway_ip .. " & SecOps", pos = {x = 2, y = 12, z = 19}},
    {id = "tp_wan",  label = "Сеть: Башня Internet (:443 / QUIC)",     pos = {x = 0, y = 13, z = 73}},
}

local function show_tp_menu(pname)
    local fs = "size[7.8,7.4]" ..
        "bgcolor[#060b16f5;true]" ..
        "label[0.3,0.2;" .. c_cyan("НЕОНОВЫЙ ТЕЛЕПОРТ // НАВИГАЦИЯ ПО АРХИТЕКТУРЕ") .. "]" ..
        "box[0.3,0.65;7.2,0.04;#00f0ff]"
    for i, d in ipairs(destinations) do
        local y = 0.8 + (i - 1) * 0.8
        fs = fs .. string.format("button_exit[0.4,%.1f;7.0,0.7;%s;%s]", y, d.id, d.label)
    end
    fs = fs .. "button_exit[2.7,6.5;2.4,0.6;close;Закрыть]"
    minetest.show_formspec(pname, "linux_kernel_3d:tp_menu", fs)
end

minetest.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= "linux_kernel_3d:tp_menu" then return end
    for _, d in ipairs(destinations) do
        if fields[d.id] then
            player:set_pos(d.pos)
            minetest.chat_send_player(player:get_player_name(), c_cyan("[TELEPORT] ") .. c_lime("Перемещение: " .. d.label))
            return
        end
    end
end)

minetest.register_node("linux_kernel_3d:teleporter", {
    description = "Неоновый телепорт между уровнями (ПКМ)",
    tiles = {"default_obsidian.png^(default_mese_block.png^[colorize:#00f0ff:230)"},
    light_source = 14,
    groups = {cracky = 2},
    on_construct = function(pos)
        minetest.get_meta(pos):set_string("infotext", "Телепорт по уровням системы\nНажмите ПКМ для выбора этажа")
    end,
    on_rightclick = function(_, _, clicker)
        show_tp_menu(clicker:get_player_name())
    end,
})

minetest.register_chatcommand("tp_os", {
    description = "Открыть меню телепортации по уровням ОС и сети",
    func = function(name)
        show_tp_menu(name)
        return true
    end,
})

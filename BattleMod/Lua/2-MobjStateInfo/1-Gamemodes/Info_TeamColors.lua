
local B = CBW_Battle

local ring_monitor_states = {
    S_RING_REDBOX1,
    S_RING_REDBOX2,
    S_REDBOX_POP1,
    S_REDBOX_POP2,

    S_RING_BLUEBOX1,
    S_RING_BLUEBOX2,
    S_BLUEBOX_POP1,
    S_BLUEBOX_POP2
}

local RECOLORABLE_MONITOR = freeslot("SPR_TGRI")

for i = 1, #ring_monitor_states do
    local state = ring_monitor_states[i]

    states[state].sprite = RECOLORABLE_MONITOR
end

local ring_monitors = {
    MT_RING_REDBOX,
    MT_RING_BLUEBOX
}

for i = 1, #ring_monitors do
    local type = ring_monitors[i]
    
    addHook("MobjSpawn", function(mo)
        if mo and mo.valid then
            mo.color = B.GetMonitorColor(i)
        end
    end, type)
end
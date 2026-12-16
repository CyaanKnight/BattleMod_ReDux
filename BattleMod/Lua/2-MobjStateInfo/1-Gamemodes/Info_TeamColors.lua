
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

rawset(_G, "redcolor_override", SKINCOLOR_RED)
rawset(_G, "bluecolor_override", SKINCOLOR_BLUE)

local teamobjects = {
	{
		[MT_REDTEAMRING] = B.GetRingColor, 
		[MT_RING_REDBOX] = B.GetMonitorColor,
		[MT_REDFLAG] = B.GetFlagColor,
		[MT_CREDFLAG] = B.GetFlagColor
	},

	{
		[MT_BLUETEAMRING] = B.GetRingColor,
		[MT_RING_BLUEBOX] = B.GetMonitorColor,
		[MT_BLUEFLAG] = B.GetFlagColor,
		[MT_CBLUEFLAG] = B.GetFlagColor
	}

}

local function ColorObjects()

	if gamestate ~= GS_LEVEL then
		return
	end

	for mo in mobjs.iterate() do

		for ctfteam = 1, 2 do

			local color = teamobjects[ctfteam][mo.type]

			if not(color) then
				continue
			end
				
			mo.color = color(ctfteam)

		end

	end
end

local function ColorPlayers()

	for player in players.iterate do

		if not(player.ctfteam) then
			continue
		end


		player.skincolor = B.GetTeamColor(player.ctfteam)

        if player.mo and player.mo.valid then
            player.mo.color = B.GetTeamColor(player.ctfteam)
        end
        
	end
end

function B.RefreshTeamColors()
    ColorObjects()
    ColorPlayers()
end


function B.ToggleTCOverride(bool)
	if bool then
		skincolor_redteam = redcolor_override
		skincolor_redring = redcolor_override
		skincolor_blueteam = bluecolor_override
		skincolor_bluering = bluecolor_override


	else
		skincolor_redteam = B.GetTeamColor(1)
		skincolor_blueteam = B.GetTeamColor(2)
		skincolor_redring = B.GetRingColor(1)
		skincolor_bluering = B.GetRingColor(2)
	end
	ColorObjects()
end

function B.OverrideTeamColor(ctfteam, skincolor)
	if ctfteam == 1 then
		redcolor_override = skincolor
        if B.Console.FindVarString("battleconfig_teamcolors", "On") then
            skincolor_redteam = redcolor_override
		    skincolor_redring = redcolor_override
        end
	elseif ctfteam == 2 then
		bluecolor_override = skincolor
        if B.Console.FindVarString("battleconfig_teamcolors", "On") then
            skincolor_blueteam = bluecolor_override
		    skincolor_bluering = bluecolor_override
        end
	end
	if B.Console.FindVarString("battleconfig_teamcolors", "On") then
		ColorObjects()
	end
end
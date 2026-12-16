local B = CBW_Battle
local CV = CBW_Battle.Console

B.SetMatchup(B.GetMatchup("sonic", "knuckles"), true)

--Clientside Variables

rawset(_G, "teamcolors_override", false)

rawset(_G, "redcolor_override", SKINCOLOR_ORANGE)
rawset(_G, "bluecolor_override", SKINCOLOR_BLUE)

local function ToggleTCOverride(bool)
	if bool == true then
		teamcolors_override = true

		skincolor_redteam = redcolor_override
		skincolor_redring = redcolor_override
		skincolor_blueteam = bluecolor_override
		skincolor_bluering = bluecolor_override
	else
		teamcolors_override = false

		skincolor_redteam = B.GetTeamColor(1)
		skincolor_blueteam = B.GetTeamColor(2)
		skincolor_redring = B.GetRingColor(1)
		skincolor_bluering = B.GetRingColor(2)
	end
end

local function OverrideTeamColor(ctfteam, skincolor)
	if ctfteam == 1 then
		redcolor_override = skincolor
        if teamcolors_override then
            skincolor_redteam = redcolor_override
		    skincolor_redring = redcolor_override
        end
	elseif ctfteam == 2 then
		bluecolor_override = skincolor
        if teamcolors_override then
            skincolor_blueteam = bluecolor_override
		    skincolor_bluering = bluecolor_override
        end
	end
end

local cvname = "battleconfig_teamcoloroverride"

-- This cvar will save, but will also activate a function, so...
CV[cvname] = CV_RegisterVar{
	name = cvname, -- no shit sherlock
	defaultvalue = "Off",
	flags = CV_CALL, -- not CV_NETVAR!!
	func = function(cv)
		ToggleTCOverride((cv.value and true) or false)
		CV.SaveCVar(cv)
	end,
	PossibleValue = CV_OnOff
}

local helptext = "teamcolors <leftteamcolor> <rightteamcolor> - Override the skincolors for both teams locally, you must have '"..cvname.."' enabled for this to display."
COM_AddCommand("teamcolors", function(_, ...)
	local args = {...}

	if not(#args) then
		args = nil
	end

	if not(args) then
		print(helptext)
		return
	end

	local redcolor = tostring(args[1])
	local bluecolor = tostring(args[2])

	if not(redcolor and bluecolor) then
		print(helptext)
		return
	end

	for i = 1, 2 do

		local color = tostring(args[i])

		local direction = ({"left", "right"})[i]

		local skincolor = R_GetColorByName(color)

		if not(skincolor) then
			print(direction.." team skincolor was not valid, it will remain unchanged.")
			continue
		end

		OverrideTeamColor(i, skincolor)
		print(direction.." team color was changed to '"..color.."'")
	end

end, COM_LOCAL)
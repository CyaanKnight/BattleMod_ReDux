local B = CBW_Battle
local CV = CBW_Battle.Console

local helptext = "teamcolors <leftteamcolor> <rightteamcolor> - Override the skincolors for both teams locally, you must have battleconfig_teamcolors enabled for this to display."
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

	local colors = ({bluecolor, redcolor})

	if not(redcolor and bluecolor) then
		print(helptext)
		return
	end

	for i = 1, 2 do

		local color = colors[i]

		local direction = ({"left", "right"})[i]

		local skincolor = R_GetColorByName(color)

		if not(skincolor and B.VerifyColor(skincolor)) then
			print(direction.." team skincolor '"..args[i].."'was not valid, it will remain unchanged.")
			continue
		end

		B.OverrideTeamColor(i, skincolor)
		print(direction.." team color was changed to '"..color.."'")
	end

	B.RefreshTeamColors()

end, COM_LOCAL)
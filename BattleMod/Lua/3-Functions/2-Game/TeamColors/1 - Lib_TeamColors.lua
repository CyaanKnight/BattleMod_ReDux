-- Team Colors
/* 
    B.RightTeam_Info and B.LeftTeam_Info contain the following

	flagsprite - Sprite to use for the flag.
    Frame 0/A - Sprite for in-game flag, left side
    Frame 1/B - Sprite for in-game flag, Right side
    Frame 2/C - Sprite for flag on HUD and gotflag indicator, left side
    Frame 3/D - Sprite for flag on HUD and gotflag indicator, right side


    The following can all use SKINCOLOR_* constants, or tables with the contents of a skincolor_t*
	skincolor
	flagcolor (skincolor by default)
	iconcolor - Color of character icon used in non-CTF gametypes
	ringcolor (skincolor by default)
	monitorcolor (skincolor by default)

    supercolor - A single SKINCOLOR_* constant that will cycle the 4 colors after it, like a vanilla supercolor
    
    static_supercolor - Boolean, if set, supercolor will act like a normal skincolor field like the other color fields.


	flagname - Custom name for flag, will automatically have the word "Flag", after it in dialogs
               Automatically set to the name of the flagcolor

    fullname - Boolean, if set, the word "Flag" will not automatically display after the flagname

*/

/*
    Team Characters
-------------------------------------------------------------------------------------------------------------------------------------------------------------
    Using B.AddTeamChar, you can add a pre-configured team that contains all of the information
    B.RightTeam_Info/B.LeftTeam_Info needs.

    B.AddTeamChar(name, table)

    name - name of the team
    table - table containing the fields in the documentation above this
-------------------------------------------------------------------------------------------------------------------------------------------------------------
    Using B.AddTeamMatchup, you can add a pre-configured matchup of two characters, and optionally provide overrides for either of them.

    B.AddTeamMatchup(name1, name2, overrides, hidden, noflip)

    name1 - Name of first character
    name2 - Name of second character

    overrides - table that can contains overrides for either character's team info, like so

    -- Example
    B.AddTeamMatchup("sonic", "metalsonic", {
        ["metalsonic"] = {
            skincolor = SKINCOLOR_YELLOW
        }
    }

    noflip - If set, the team will not randomly switch left and right on load
    
    This code creates a matchup between Sonic and Metal Sonic. When this specific matchup is active, Metal Sonic's team will always be yellow.
-------------------------------------------------------------------------------------------------------------------------------------------------------------
    hidden - Boolean, if set, this matchup will never be picked randomly, and can only be accessed via the level header

*/

/*
    Level Header usage (CASE INSENSITIVE)

    If a given map does NOT use TOL_CTF, by default, a team gametype will have teams randomly picked by picking a random matchup.
-------------------------------------------------------------------------------------------------------------------------------------------------------------
    If you want to configure your map to use a specific matchup, or pick randomly from a specific pool of matchups...

    # Example
    Lua.TeamColors_Matchups = sonic|knuckles,amy|metalsonic

    This will have your map randomly pick either Sonic & Knuckles, or Amy & Metal Sonic, as the teams.

    Note that the matchups do not actually have to exist in Lua to be used here. If no overrides are set, the defaults for each character are used.
    
    You cannot set character matchup overrides in the level header, but you can manually override team aspects statically.
-------------------------------------------------------------------------------------------------------------------------------------------------------------
    By default, there is a random chance to flip the teams. If you don't want this then use

    # Example
    Lua.TeamColors_TeamFlip = false
-------------------------------------------------------------------------------------------------------------------------------------------------------------
    If you want your map to always use a specific team configuration, you can set Lua.TeamColors_Matchups to only one matchup.

    Alternatively, you can manually override each of the character fields as follows.

    ---> Let *** be either Left or Right <---



    Lua.***Team_flagsprite - Set to full SPR_* constant, no quotation marks
    
    The following can only be set as SKINCOLOR_* constants 
    Lua.***Team_skincolor
    Lua.***Team_flagcolor
    Lua.***Team_ringcolor
    Lua.***Team_monitorcolor

    Lua.***Team_supercolor - Set to the first supercolor in a set of 5, as a SKINCOLOR_* constant.
    Lua.***Team_static_supercolor - Boolean, if set to true, Lua.***Team_supercolor can be set to a single SKINCOLOR_* constant

    Lua.***Team_flagname - Custom name for flag, will automatically have the word "Flag", after it in dialogs
    Lua.***Team_fullname - Boolean, if set, the word "Flag" will not automatically display after the flagname
-------------------------------------------------------------------------------------------------------------------------------------------------------------
*/
    
local B = CBW_Battle
local CV = CBW_Battle.Console

--Internal NetVars (You can probably ignore these)
B.FlipTeams = false
B.MatchupKey = 1
B.MapMatchupKey = nil



-- The order of things
local enum_table = {
    "flagsprite",
    "skincolor",
    "flagcolor",
    "ringcolor",
    "monitorcolor",
    "supercolor",
    "static_supercolor",
    "flagname",
    "fullname"
}

local debug = false

local function dprint(...)
    if debug then
        print(...)
    end
end

B.TeamChars = {}

-- Random Picks
B.Matchups = {}

B.Matchup_Lookup = {}

/* Matchup Table
   
        {char1, char2, overrides}

*/

function B.AddTeamChar(name, info)
    assert(name, "You must provide a character name!")
    assert(info, "You must provide character info!")

    assert(type(info)=="table", "character info must be a table!")

    assert(info.flagsprite, "flagsprite must be set!")
    assert(info.skincolor, "skincolor must be set!")

	info.name = name

    B.TeamChars[name] = info

    dprint("Added TeamChar '"..name.."'")
end

function B.ValidTeamChar(char)
	if B.TeamChars[char] then
		return true
	else
		return false
	end
end

function B.AddTeamMatchup(char1, char2, overrides, hidden, noflip)
    assert(char1 and B.TeamChars[char1], "char1 must already be added!")
    assert(char2 and B.TeamChars[char2], "char2 must already be added!")

    table.insert(B.Matchups, {left=char1, right=char2, overrides=overrides, hidden=hidden, noflip=noflip})
    B.Matchup_Lookup[char1.."|"..char2] = #B.Matchups

    dprint("Added matchup '"..char1.."|"..char2.."'")
end

function B.GetMatchup(left, right)

    assert(B.TeamChars[left] and B.TeamChars[right], "Both characters must already be added!")

    local overrides = nil
    local hidden = false
    local noflip = false

    local pair = left.."|"..right

    if B.Matchup_Lookup[pair] then
        dprint("matchup '"+pair+"' found, using special data")

        local matchup = B.Matchups[B.Matchup_Lookup[pair]]

        overrides = matchup.overrides
        hidden = matchup.hidden
        noflip = matchup.noflip
    end

    return {left=left, right=right, overrides=overrides, hidden=hidden, noflip=noflip}
end

function B.SetMatchup(matchup, noflip)

    local left = matchup.left
    local right = matchup.right

    if not(matchup.noflip or noflip) then
        if B.FlipTeams then
            left = matchup.right
            right = matchup.left
        end
    end

	B.LeftTeam_Info = {}
    B.RightTeam_Info = {}

	local characters = {B.TeamChars[left], B.TeamChars[right]}

	for i = 1, #characters do
		local teamChar = characters[i]

		for k, v in pairs(teamChar) do
			if i == 1 then
				B.LeftTeam_Info[k] = v
			elseif i == 2 then
				B.RightTeam_Info[k] = v
			end
		end
	end

    if matchup.overrides then

        for i = 1, #enum_table do
            local var = enum_table[i]


           B.LeftTeam_Info[var] = overrides[left][var]
           B.RightTeam_Info[var] = overrides[right][var]
        end
    end
end

function B.GetRandomMatchup()
    local list = B.Matchups
    local num = P_RandomRange(1, #list)

	B.MatchupKey = num

    local matchup = list[B.MatchupKey]

    dprint("Got matchup '"+matchup.left+"|"+matchup.right+"'")

    return matchup
end

function B.SetRandomTeams()
	if not(B.RandomTeamBlacklist[gametype]) then
		dprint("Setting teams to random matchup")
		B.LeftTeam_Info = {}
		B.RightTeam_Info = {}
		B.SetMatchup(B.GetRandomMatchup())
	end
end


function B.VerifyColor(color)
	if pcall(do return skincolors[color] end) then
		return true
	else
		return false
	end
end

function B.GetChatMap(color)
	if pcall(do return skincolors[color].chatcolor end) then
		return skincolors[color].chatcolor
	else
		return 0
	end
end

local textmapToEsc = {
	[0] = "\x80",
	[V_MAGENTAMAP] = "\x81",
	[V_YELLOWMAP] = "\x82",
	[V_GREENMAP] = "\x83",
	[V_BLUEMAP] = "\x84",
	[V_REDMAP] = "\x85",
	[V_GRAYMAP] = "\x86",
	[V_ORANGEMAP] = "\x87",
	[V_SKYMAP] = "\x88",
	[V_PURPLEMAP] = "\x89",
	[V_AQUAMAP] = "\x8A",
	[V_PERIDOTMAP] = "\x8B",
	[V_AZUREMAP] = "\x8C",
	[V_BROWNMAP] = "\x8D",
	[V_ROSYMAP] = "\x8E",
	[V_INVERTMAP] ="\x8F"
}

function B.GetChatEsc(chatmap)
	if textmapToEsc[chatmap] then
		return textmapToEsc[chatmap]
	else
		return "\x80"
	end
end

function B.GetTeamColor(ctfteam)
	local info

	if ctfteam == 1 then
		info = B.RightTeam_Info
	elseif ctfteam == 2 then
		info = B.LeftTeam_Info
	else
		error("ctfteam must be either 1 or 2!")
		return nil
	end

	local color = info.skincolor

	if B.Console.FindVarString("battleconfig_teamcolors", "On") then
		color = ({redcolor_override, bluecolor_override})[ctfteam]
	end

	if color and B.VerifyColor(color) then
		return color
	else
		error("ctfteam "..ctfteam.." skincolor is not valid! ()")
	end
end

function B.GetFlagColor(ctfteam)

	local info

	if ctfteam == 1 then
		info = B.RightTeam_Info
	elseif ctfteam == 2 then
		info = B.LeftTeam_Info
	else
		error("ctfteam must be either 1 or 2!")
		return nil
	end

	local color = info.flagcolor

	if B.Console.FindVarString("battleconfig_teamcolors", "On") then
		color = ({redcolor_override, bluecolor_override})[ctfteam]
	end

	if color and B.VerifyColor(color) then
		return color
	else
		return B.GetTeamColor(ctfteam)
	end
end

function B.GetRingColor(ctfteam)

	local info

	if ctfteam == 1 then
		info = B.RightTeam_Info
	elseif ctfteam == 2 then
		info = B.LeftTeam_Info
	else
		error("ctfteam must be either 1 or 2!")
		return nil
	end

	local color = info.ringcolor

	if B.Console.FindVarString("battleconfig_teamcolors", "On") then
		color = ({redcolor_override, bluecolor_override})[ctfteam]
	end

	if color and B.VerifyColor(color) then
		return color
	else
		return B.GetTeamColor(ctfteam)
	end
end

function B.GetIconColor(ctfteam)

	local info

	if ctfteam == 1 then
		info = B.RightTeam_Info
	elseif ctfteam == 2 then
		info = B.LeftTeam_Info
	else
		error("ctfteam must be either 1 or 2!")
		return nil
	end

	local color = info.iconcolor

	if B.Console.FindVarString("battleconfig_teamcolors", "On") then
		color = SKINCOLOR_CARBON
	end

	if color and B.VerifyColor(color) then
		return color
	else
		return B.GetTeamColor(ctfteam)
	end
end


function B.GetMonitorColor(ctfteam)

	local info

	if ctfteam == 1 then
		info = B.RightTeam_Info
	elseif ctfteam == 2 then
		info = B.LeftTeam_Info
	else
		error("ctfteam must be either 1 or 2!")
		return nil
	end

	local color = info.monitorcolor

	if B.Console.FindVarString("battleconfig_teamcolors", "On") then
		color = ({redcolor_override, bluecolor_override})[ctfteam]
	end

	if color and B.VerifyColor(color) then
		return color
	else
		return B.GetTeamColor(ctfteam)
	end
end

function B.GetTeamSuperColor(ctfteam)

	local info
	local string

	if ctfteam == 1 then
		info = B.RightTeam_Info
	elseif ctfteam == 2 then
		info = B.LeftTeam_Info
	else
		error("ctfteam must be either 1 or 2!")
		return nil
	end

	local color = info.supercolor

	if B.Console.FindVarString("battleconfig_teamcolors", "On") then
		color = ({redcolor_override, bluecolor_override})[ctfteam]
	end

	if color and B.VerifyColor(color) then
		return color
	else
		return false
	end
end

function B.GetFlagName(ctfteam)

	local info
	local name

	if ctfteam == 1 then
		info = B.RightTeam_Info
		name = "RED"
	elseif ctfteam == 2 then
		info = B.LeftTeam_Info
		name = "BLUE"
	else
		error("ctfteam must be either 1 or 2!")
		return nil
	end

	-- Left Flag Name
	if info.flagname then
		name = info.flagname:upper()
	else
		name = R_GetNameByColor(B.GetFlagColor(ctfteam)):upper()
	end

	-- This is placed after the team gets renamed into a custom one.
	local len = name:len()
	local appendsflag = (len >= 4 and name:sub(len-3, len):upper() == "FLAG") -- checks if the flag name already has "flag" at the end of its name

	if info.fullname or appendsflag then
		return name -- Use the name as-is
	else
		name = $+" FLAG"
	end

	return name
end

function B.GetFlagSprite(ctfteam)
	local info

	if ctfteam == 1 then
		info = B.RightTeam_Info
	elseif ctfteam == 2 then
		info = B.LeftTeam_Info
	else
		error("ctfteam must be either 1 or 2!")
		return nil
	end

	return info.flagsprite
end

function B.GetTeamInfo(ctfteam)
    local info

	if ctfteam == 1 then
		info = B.RightTeam_Info
	elseif ctfteam == 2 then
		info = B.LeftTeam_Info
	else
		error("ctfteam must be either 1 or 2!")
		return nil
	end

    return info
end

local teams = {
	{"right", "red"},
	{"left", "blue"}
}

local search_table = enum_table

table.insert(search_table, 1, "character")

function B.SetTeamInfoVar(ctfteam, field, value)
	if ctfteam == 1 then
		B.RightTeam_Info[field] = value
	elseif ctfteam == 2 then
		B.LeftTeam_Info[field] = value
	else
		error("ctfteam must be either 1 or 2!")
		return nil
	end
end


function B.MapHasTeamInfo(mapnum)
	local header = (pcall(do return mapheaderinfo[mapnum] end) and mapheaderinfo[mapnum]) or nil

	if not(header) then
		return false
	end

	local matchups_string = header["teamcolors_matchups"]

	if matchups_string then
		return true
	end

	local flipstring = header["teamcolors_teamflip"]

	if flipstring then
		return true
	end 

	for ctfteam = 1, 2 do
		for name = 1, 2 do
			local prefix = teams[ctfteam][name]

			for i = 1, #search_table do
				local field = search_table[i]:lower()
				local headerval = header[prefix+"team_"+field]

				if headerval then
					dprint("Level Header info found.")
					return true
				end
			end
		end
	end

	return false
end

-- https://gist.github.com/akornatskyy/63100a3e6a971fd13456b6db104fb65b
local function split_with_comma(str)
  local fields = {}
  for field in str:gmatch('([^,]+)') do
    fields[#fields+1] = field
  end
  return fields
end

local function split_with_bar(str)
  local fields = {}
  for field in str:gmatch('([^|]+)') do
    fields[#fields+1] = field
  end
  return fields
end



function B.SetMapTeams(mapnum)
	
	local header = (pcall(do return mapheaderinfo[mapnum] end) and mapheaderinfo[mapnum]) or nil

	if not(header) then
		return false
	end

	local matchups_string = header["teamcolors_matchups"]

	-- True by default
	local flip = (not((header["teamcolors_teamflip"] == "false") or (header["teamcolors_teamflip"] == "off")) and true) or false

	if (gametype == GT_BATTLECTF) or (gametype == GT_CTF) then
		-- False by default
		flip = ((header["teamcolors_teamflip"] == "true") or (header["teamcolors_teamflip"] == "on") and true) or false
	end


	local matched_up = false
	if matchups_string then
		matchups_string = $:lower()

		-- {"sonic|tails", "sonic|knuckles"}
		local matchups_stringlist = split_with_comma(matchups_string)

		local matchup_list = {}

		for i = 1, #matchups_stringlist do
			local matchup_string = matchups_stringlist[i]

			local char_list = split_with_bar(matchup_string)

			if not(B.ValidTeamChar(char_list[1]:lower()) and B.ValidTeamChar(char_list[2]:lower())) then
				continue
			end

			table.insert(matchup_list, {char_list[1]:lower(), char_list[2]:lower(), not(flip)})
		end
		
		local selected_matchup

		local mapmatchupkey = P_RandomRange(1, #matchup_list)

		B.MapMatchupKey = mapmatchupkey

		if not(#matchup_list and matchup_list and B.MapMatchupKey) then
			selected_matchup = {"sonic", "knuckles", true}
		else
			selected_matchup = matchup_list[B.MapMatchupKey]
		end


		

		B.SetMatchup(B.GetMatchup(selected_matchup[1], selected_matchup[2]), selected_matchup[3])
		matched_up = true
	end



	for ctfteam = 1, 2 do
		for name = 1, 2 do
			local prefix = teams[ctfteam][name]

			for i = 1, #search_table do
				local field = search_table[i]:lower()
				local headerval = header[prefix+"team_"+field]

				if not(headerval) then
					continue
				end

				local value = nil
				if field == "character" then
					if B.TeamChars[field:lower()] then
						for char_index = 1, #enum_table do
							local char_field = enum_table[char_index]
							B.SetTeamInfoVar(ctfteam, char_field, B.TeamChars[field:lower()][headerval:lower()])
						end
					end
				elseif field == "flagsprite" then
					value = _G[headerval:upper()]
				elseif field == "skincolor" then
					local NameToColor = R_GetColorByName(headerval:lower())
					
					if NameToColor then
						value = NameToColor
					elseif _G[headerval:upper()] then
						value = _G[headerval:upper()]
					end

					B.SetTeamInfoVar(ctfteam, "flagcolor", value)
					B.SetTeamInfoVar(ctfteam, "ringcolor", value)
					B.SetTeamInfoVar(ctfteam, "monitorcolor", value)
				elseif field == "flagcolor" or field == "ringcolor" or field == "monitorcolor" or field == "iconcolor" then
					local NameToColor = R_GetColorByName(headerval:lower())
					
					if NameToColor then
						value = NameToColor
					elseif _G[headerval:upper()] then
						value = _G[headerval:upper()]
					end
				elseif field == "supercolor" then
					local NameToColor = R_GetSuperColorByName(headerval:lower())
					
					if NameToColor then
						value = NameToColor
					elseif _G[headerval:upper()] then
						value = _G[headerval:upper()]
					end
				elseif (field == "static_supercolor") or (field == "fullname") then
					if headerval == "true" then
						value = true
					else
						value = false
					end
				elseif field == "flagname" then
					value = headerval:upper()
				end

				B.SetTeamInfoVar(ctfteam, field, value)
			end
		end
	end

	if flip and not(matched_up) then
		if B.FlipTeams then

			local right = B.GetTeamInfo(1)
			local left = B.GetTeamInfo(2)

			B.RightTeam_Info = left
			B.LeftTeam_Info = right
		end
	end
end

function B.TeamColors(map)
	B.FlipTeams = (P_RandomRange(0,1) and true) or false
	B.SetMatchup(B.GetMatchup("sonic", "knuckles"), true)
	if B.MapHasTeamInfo(map) then
		B.RightTeam_Info = {}
		B.LeftTeam_Info = {}
		B.SetMatchup(B.GetMatchup("sonic", "knuckles"), true)
		B.SetMapTeams(map)
	else
		B.SetRandomTeams()
	end
	skincolor_redteam = B.GetTeamColor(1)
	skincolor_blueteam = B.GetTeamColor(2)
	skincolor_redring = B.GetRingColor(1)
	skincolor_bluering = B.GetRingColor(2)
end

if debug then
	COM_AddCommand("setmatchup", function(_, char1, char2)
		CBW_Battle.SetMatchup(B.GetMatchup(tostring(char1):lower(), tostring(char2):lower()), true)
		skincolor_redteam = B.GetTeamColor(1)
		skincolor_blueteam = B.GetTeamColor(2)
		skincolor_redring = B.GetRingColor(1)
		skincolor_bluering = B.GetRingColor(2)
	end, COM_ADMIN)

	local colorvars = {
		["skincolor"] = true,
		["flagcolor"] = true,
		["iconcolor"] = true,
		["ringcolor"] = true,
		["monitorcolor"] = true
	}

	COM_AddCommand("setcolor", function(_, side, var, val)
		local info

		if not colorvars[tostring(var):lower()] then
			return
		end

		if side == "left" then
			B.LeftTeam_Info[var] = R_GetColorByName(val)
		else
			B.RightTeam_Info[var] = R_GetColorByName(val)
		end
		skincolor_redteam = B.GetTeamColor(1)
		skincolor_blueteam = B.GetTeamColor(2)
		skincolor_redring = B.GetRingColor(1)
		skincolor_bluering = B.GetRingColor(2)
	end, COM_ADMIN)


end
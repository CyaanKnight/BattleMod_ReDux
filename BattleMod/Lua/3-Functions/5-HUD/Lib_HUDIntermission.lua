-- Draw the flags/logos for our custom teams on the intermission screen
-- This only works if the graphics are nulled out (as they are in BM)
-- Because of this, BM needs to be loaded after any mods that draw on intermission during the score phase

local B = CBW_Battle

B.CustomIntermissionFlags = function(v)

    local left_flag = v.getSpritePatch(B.GetFlagSprite(2), 2)
    local left_color = v.getColormap(0, B.GetFlagColor(2))

    local right_flag = v.getSpritePatch(B.GetFlagSprite(1), 3)
    local right_color = v.getColormap(0, B.GetFlagColor(1))

    v.drawScaled(FU*128 - FixedDiv(FU*left_flag.width, FU*4), FU*2, FU/2, left_flag, 0, left_color)

    v.drawScaled(FU*192 - FixedDiv(FU*right_flag.width, FU*4), FU*2, FU/2, right_flag, 0, right_color)

end

B.CustomIntermissionEmblems = function(v)

    local left_flag = v.getSpritePatch(B.GetFlagSprite(2), 4)
    local left_color = v.getColormap(0, B.GetFlagColor(2))
    local left_iconcolor = v.getColormap(0, B.GetIconColor(2))

    local right_flag = v.getSpritePatch(B.GetFlagSprite(1), 5)
    local right_color = v.getColormap(0, B.GetFlagColor(1))
    local right_iconcolor = v.getColormap(0, B.GetIconColor(1))


    local teamhud = B.TeamHUDInfo[gametype] or B.TeamHUDInfo[GT_TEAMARENA]

    local border = (teamhud.border_type) or "TEAM_ARENA"

    local icon_scale = teamhud.icon_scale or (FRACUNIT/2)
	local flag_scale = FRACUNIT-(FRACUNIT/4)

	local xoffset = -6
	local yoffset = -10

	local xoffset_border = teamhud.border_xoffset or 0
	local yoffset_border = teamhud.border_yoffset or 0

    local frame = v.cachePatch(border)

    -- Frames
    v.drawScaled(FU*128 - FixedDiv(FU*left_flag.width, FU*4)+(xoffset_border*FU), FU*2+(yoffset_border*FU), icon_scale, frame, 0, left_color)
    v.drawScaled(FU*192 - FixedDiv(FU*right_flag.width, FU*4)+(xoffset_border*FU), FU*2+(yoffset_border*FU), icon_scale, frame, 0, right_color)

    -- Emblems
    v.drawScaled(FU*128 - FixedDiv(FU*left_flag.width, FU*4)+(xoffset*FU), FU*2+(yoffset*FU), flag_scale, left_flag, 0, left_iconcolor)
    v.drawScaled(FU*192 - FixedDiv(FU*right_flag.width, FU*4)+(xoffset*FU), FU*2+(yoffset*FU), flag_scale, right_flag, 0, right_iconcolor)

end

CBW_Battle.UseIntIcons = true

B.CustomIntermissionIcons = function(v)
    if gametype == GT_BATTLECTF or gametype == GT_CTF then
        B.CustomIntermissionFlags(v)
    else
        B.CustomIntermissionEmblems(v)
    end
end

hud.add(function(v)
    if not(CBW_Battle.UseIntIcons) then
        return
    end

    B.CustomIntermissionIcons(v)
end, "intermission")
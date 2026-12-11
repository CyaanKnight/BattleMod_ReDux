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

    local border = "TEAM_"

    local icon_scale = FRACUNIT/2
	local flag_scale = FRACUNIT-(FRACUNIT/4)

	local xoffset = -6
	local yoffset = -10

	local xoffset_border = 0
	local yoffset_border = 0

    if B.RubyGametype() then
		icon_scale = $+(FRACUNIT/6)
		xoffset_border = $-4
		yoffset_border = $-2
		border = $+"RUBY"
	elseif B.DiamondGametype() then
		icon_scale = $+(FRACUNIT/7)
		xoffset_border = $-3
		yoffset_border = $-1
		border = $+"WT"
	elseif B.CPGametype() then
		border = $+"ZC"
	elseif (gametype == GT_SURVIVAL) or (gametype == GT_TEAMSURVIVAL) then
		icon_scale = $+(FRACUNIT/4)
		xoffset_border = $-6
		yoffset_border = $-2
		border = $+"SURVIVAL"
	else
		border = $+"ARENA"
	end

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
local B = CBW_Battle
local CV = B.Console
local DBG_GAMELOGIC = true

local CONS_Debug = function(debug, message)
	for player in players.iterate do
		if debug and devparm then CONS_Printf(player, message) end
	end
end

freeslot("sfx_ovheal")
sfxinfo[sfx_ovheal].caption = "\200".."Overhealed!".."\x80"

function A_ExtraLife(actor)
	if not (actor.target and actor.target.player) then
		CONS_Debug(DBG_GAMELOGIC, "Powerup has no target.\n")
		return
	end
    if B.BattleGametype() and CV.RingLimit.value and not G_GametypeUsesLives() then
        actor.target.player.gotmaxrings = $+100
		S_StartSound(actor.target, sfx_ovheal)
    end
    super(actor) --same as source
end
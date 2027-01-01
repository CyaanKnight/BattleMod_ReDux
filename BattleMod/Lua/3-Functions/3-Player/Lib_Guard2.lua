assert(not Lumy_Shield, "Loaded multiple instances of Shield")
rawset(_G, "Lumy_Shield", {})
local color = "\140"
local S = Lumy_Shield
local USE_SHITALAR = true

freeslot("sfx_grdon","sfx_grdoff","sfx_grdonu","sfx_grdofu","sfx_grdhit","sfx_grdmed","sfx_grdstr","sfx_shbrk","sfx_dizzy","sfx_dizzyl","sfx_barbrk","sfx_fbrbrk","sfx_shperf",
"S_PLAY_SHIELDSTUN", "MT_GUARDORB","S_GUARD_IDLE","S_GUARD_ACTIVE","SPR_GSHI","SPR2_SHIT", "SPR2_GARD")

sfxinfo[sfx_grdon].caption = "Guard on"
sfxinfo[sfx_grdonu].caption = "Guard on"
sfxinfo[sfx_grdoff].caption = "Guard off"
sfxinfo[sfx_grdofu].caption = "Guard off"
sfxinfo[sfx_grdhit].caption = "Guard hit"
sfxinfo[sfx_grdmed].caption = "Guard hit!"
sfxinfo[sfx_grdstr].caption = "Guard strong hit!"
sfxinfo[sfx_shbrk].caption = "Guard shattering"
sfxinfo[sfx_dizzy].caption = "Dizzy"
sfxinfo[sfx_dizzyl].caption = "Bird chirping"
sfxinfo[sfx_barbrk].caption = "Barrier break"
sfxinfo[sfx_fbrbrk].caption = "Final barrier break"
sfxinfo[sfx_shperf].caption = "Perfect block"

mobjinfo[MT_GUARDORB] = {
	spawnstate = S_GUARD_IDLE, 
	spawnhealth = 1000, 
	radius = 2*FRACUNIT, 
	height = 2*FRACUNIT, 
	dispoffset = 3,
	reactiontime = 1,
	mass = 1,
	flags = MF_SCENERY|MF_NOGRAVITY|MF_NOBLOCKMAP|MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOCLIPTHING
}
states[S_GUARD_IDLE] = {
	sprite = SPR_GSHI,
	frame = A|FF_ANIMATE|FF_FULLBRIGHT|FF_TRANS20,
	tics = -1,
	var1=3,
	var2=E,
	nextstate = S_GUARD_IDLE,
}
states[S_GUARD_ACTIVE] = {
	sprite = SPR_GSHI,
	frame = A|FF_FULLBRIGHT,
	tics = -1,
	nextstate = S_GUARD_ACTIVE,
}

mobjinfo[MT_THROWNAUTOMATIC].fixedshielddamage = 1
mobjinfo[MT_THROWNAUTOMATIC].fixedshieldflash = 1
mobjinfo[MT_THROWNSCATTER].shielddamage = 25
mobjinfo[MT_THROWNBOUNCE].shielddamage = 10
mobjinfo[MT_THROWNEXPLOSION].shielddamage = 55
mobjinfo[MT_THROWNGRENADE].shielddamage = 35

--client, save-able option
S.CCV_sfx = CV_RegisterVar{
	name = "shield_sfx",
	flags = CV_SHOWMODIF,
	PossibleValue = {Ultimate = 0, Melee = 1, Fighters = 2},
	defaultvalue = "Melee",
}

--modifiable framedata
S.CV_drain = CV_RegisterVar{
	name = "sh_draindelay",
	defaultvalue = 2, --amount of frames between each shield drain while shielding. Lower is faster drain, higher is slower drain
	flags = CV_NETVAR,
	PossibleValue = {MIN = 1, MAX = 999}
}
S.CV_regen = CV_RegisterVar{
	name = "sh_regendelay",
	defaultvalue = 3, --amount of frames between each shield regen while not shielding. Lower is faster regen, higher is slower regen
	flags = CV_NETVAR,
	PossibleValue = {MIN = 1, MAX = 999}
}
S.CV_hitpenalty = CV_RegisterVar{
	name = "sh_hitpenalty",
	defaultvalue = 15, --amount of shield lost when hit while shielding
	flags = CV_NETVAR,
	PossibleValue = {MIN = -999, MAX = 999}
}
S.CV_tapcost = CV_RegisterVar{
	name = "sh_tapcost",
	defaultvalue = -5, --amount of shield lost when letting go of shield. meant to discourage spamming
	flags = CV_NETVAR,
	PossibleValue = {MIN = -999, MAX = 999}
}
S.CV_stale = CV_RegisterVar{
	name = "sh_stale",
	defaultvalue = TICRATE, --how long the player's regen will be dampened after letting go of shield. also doubles tapcost
	flags = CV_NETVAR,
	PossibleValue = {MIN = -999, MAX = 999}
}
S.CV_cooldown = CV_RegisterVar{
	name = "sh_cooldown",
	defaultvalue = 15, --self-explanatory
	flags = CV_NETVAR,
	PossibleValue = {MIN = 1, MAX = 999}
}
S.CV_inv = CV_RegisterVar{
	name = "sh_inv",
	defaultvalue = 7, --i-frames granted after successfully shielding an attack
	flags = CV_NETVAR,
	PossibleValue = {MIN = 0, MAX = 999}
}
S.CV_stun = CV_RegisterVar{
	name = "sh_breakstun",
	defaultvalue = 140, --amount of stun frames applied when shield breaks
	flags = CV_NETVAR,
	PossibleValue = {MIN = 0, MAX = 999}
}
S.CV_hitstun = CV_RegisterVar{
	name = "sh_hitstun",
	defaultvalue = 7, --after blocking an attack, you can't let go from shield for this amount of frames
	flags = CV_NETVAR,
	PossibleValue = {MIN = 0, MAX = 999}
}
S.CV_strbonus = CV_RegisterVar{
	name = "sh_strbonus",
	defaultvalue = 5, --extra damage points for every strength level of the attack (battlemod)
	flags = CV_NETVAR,
	PossibleValue = {MIN = -999, MAX = 999}
}
local enabled = CV_RegisterVar{
	name = "sh_enabled",
	defaultvalue = "On",
	flags = CV_NETVAR,
	PossibleValue = {Off = 0, RingslingerOnly = 1, On = 2}
}
S.CV_perfect = CV_RegisterVar{
	name = "sh_perfect",
	defaultvalue = 4, --activating shield will make your block be perfect for this amount of frames
	flags = CV_NETVAR,
	PossibleValue = {MIN = 0, MAX = 999}
}
S.CV_perfectrelease = CV_RegisterVar{
	name = "sh_perfectrelease",
	defaultvalue = 4, --releasing shield will make your block be perfect for this amount of frames
	flags = CV_NETVAR,
	PossibleValue = {MIN = 0, MAX = 999}
}
S.CV_maxshield = CV_RegisterVar{
	name = "sh_max",
	defaultvalue = 100,
	flags = CV_NETVAR,
	PossibleValue = {MIN = 1, MAX = 900}
}
S.CV_selfbreak = CV_RegisterVar{
	name = "sh_selfbreak",
	defaultvalue = 1, --if enabled, you can break your own shield by draining it completely
	flags = CV_NETVAR,
	PossibleValue = {Off = 0, On = 1}
}
S.CV_omnishield = CV_RegisterVar{
	name = "sh_omnishield",
	defaultvalue = 1, --if enabled, EVERYTHING can be shielded, including non-player sources
	flags = CV_NETVAR,
	PossibleValue = {Off = 0, On = 1}
}
S.CV_pity = CV_RegisterVar{
	name = "sh_pity",
	defaultvalue = 20, --if you take damage, you will gain this much shield back over time
	flags = CV_NETVAR,
	PossibleValue = {MIN = -999, MAX = 999}
}
S.CV_pushback = CV_RegisterVar{
	name = "sh_pushback",
	defaultvalue = 6, --knockback from blocking something and attacking a blocking player
	flags = CV_NETVAR,
	PossibleValue = {MIN = -999, MAX = 999}
}
S.CV_lag = CV_RegisterVar{
	name = "sh_endlag",
	defaultvalue = 3, --length of vulnerability window when letting go of shield, multiplied by speed or spinning
	flags = CV_NETVAR,
	PossibleValue = {MIN = 0, MAX = 35}
}
S.CV_parry = CV_RegisterVar{
	name = "sh_parry",
	defaultvalue = "Off",
	flags = CV_NETVAR,
	PossibleValue = CV_OnOff
}
S.CV_superfly = CV_RegisterVar{
	name = "sh_superfly",
	defaultvalue = 2, --similar to sh_draindelay, but only applies when flying as super
	flags = CV_NETVAR,
	PossibleValue = {MIN = 0, MAX = 999}
}

--functions to make stuff easier
S.resetPlayerVars = function(player)
	player.shield = 50
	player.shielding = 0
	player.shieldcooldown = S.CV_cooldown.value
	player.shieldstun = 0
end
addHook("PlayerSpawn", S.resetPlayerVars)

states[S_PLAY_SHIELDSTUN] = {SPR_PLAY, SPR2_CNT1, 7, nil, 0, 0, S_PLAY_SHIELDSTUN}
S.doStun = function(player) --runs every frame to update player's sprites and control
	local mo = player.mo
	if not mo then return end
	if player.shieldstun then
		player.powers[pw_nocontrol] = max($,1)
		player.weapondelay = max($,1)
		if P_IsObjectOnGround(mo) and not (player.tumble or player.shieldstun == S.CV_stun.value)
			if mo.state != S_PLAY_SHIELDSTUN then
				if not mo.pushtics then
					S_StartSound(mo,sfx_dizzy)
					S_StartSound(mo,sfx_dizzyl)
				end
				player.shield = max($,2)
				mo.sprite2 = SPR2_STND
				mo.state = S_PLAY_SHIELDSTUN
			end
			--VFX
			local spd = 4
			local angle = leveltime*ANG1*spd
			local radius = 64*FRACUNIT
			local x = FixedMul(cos(angle), radius)
			local y = FixedMul(sin(angle), radius)
			local z = sin(leveltime*FRACUNIT*TICRATE*spd)*32
			local star = P_SpawnMobjFromMobj(mo,x,y,mo.height+z,MT_THOK)
			local star2 = P_SpawnMobjFromMobj(mo,-x,-y,mo.height-z,MT_THOK)
			local function wrapValue(value, minValue, maxValue)
				local range = maxValue - minValue + 1
				return ((value - minValue) % range + range) % range + minValue
			end	
			if star and star.valid then
				star.sprite = SPR_NSTR
				star.frame = wrapValue(leveltime/3, 0, 14)
				star.scale = $/2
				star.destscale = 1
			end
			if star2 and star2.valid then
				star2.sprite = SPR_NSTR
				star2.frame = wrapValue(-leveltime/3, 0, 14)
				star2.scale = $/2
				star2.destscale = 1
			end
		else
			mo.state = S_PLAY_PAIN
		end
		if CBW_Battle then
			mo.skidtime = nil
			mo.recoilangle = nil
			mo.recoilthrust = nil
		end
	else
		player.shieldstun = 0
		if mo.state == S_PLAY_SHIELDSTUN then
			mo.state = S_PLAY_STND
		end
	end
	player.shieldstun = max(0,$-1)
end

S.shieldBreak = function(player) --player just broke their shield
	local B = CBW_Battle
	local pmo = player.mo
	S_StartSound(pmo,S.CCV_sfx.value!=2 and sfx_shbrk or sfx_fbrbrk)
	--vfx
	local px, py, pz = pmo.x, pmo.y, pmo.z + (pmo.height/2)
	local rad = pmo.scale*256
	for n = 0, 7 do
		local obj = n % 2 == 0 and MT_NIGHTSPARKLE or MT_IVSP
		P_SpawnParaloop(px, py, pz, rad, 16, obj, n*ANGLE_22h, nil, true)
	end
	local w = P_SpawnMobj(pmo.x, pmo.y, pmo.z, MT_THOK)
	w.sprite = SPR_STAB
	w.colorized = true
	w.color = SKINCOLOR_SUPERSILVER1
	w.scale = pmo.scale
	w.scalespeed = pmo.scale
	w.destscale = pmo.scale*7
	w.fuse = 99
	w.target = pmo
	--resetting player
	S.resetPlayerVars(player)
	player.shield = 1 --anticheese
	pmo.sprite2 = SPR2_STND
	--setting stun and physics
	player.shieldstun = S.CV_stun.value
	if not B then
		pmo.state = S_PLAY_PAIN
		P_SetObjectMomZ(pmo, player.jumpfactor*(39/4), false)
		player.powers[pw_nocontrol] = max($,35)
		return
	end
	local force = player.speed < 3*pmo.scale
	B.DoPlayerTumble(player, 50, pmo.angle, pmo.scale*3, force, true)
	B.ZLaunch(pmo, 7 * pmo.scale, false)
end

S.changeShield = function(player, value, natural) --just so i don't have to check for a shieldbreak everytime
	if player.shield == nil then return end
	if player.guard and player.guard == 2 then
		player.futureshield = S.CV_maxshield.value
		return
	end

	player.shield = $+value
	if player.shield < 0 then
		player.shield = 0
		local naturalbreakprotection = natural and not S.CV_selfbreak.value
		if player.powers[pw_flashing] < 1 and not (player.shieldstun or naturalbreakprotection) then
			S.shieldBreak(player)
			return "broke"
		end
	end
end

S.CapeChase = function(mo)
	if (mo and mo.valid and mo.target) then
		A_CapeChase(mo, FRACUNIT*20, 0)
	end
end
addHook("MobjThinker", S.CapeChase, MT_GUARDORB)

S.SafeMoveOrigin = function(obj, x, y, z)
	if P_MoveOrigin then
		P_MoveOrigin(obj, x, y, z)
	else
		P_TeleportMove(obj, x, y, z)
	end
end

S.renderShield = function(player) --visuals
	local pmo = player.mo
	if player.shielding and (pmo and pmo.valid) then
		local maxs = player.maxshield or 100
		local size = FixedMul(player.shieldscale, (pmo.scale/maxs) * max(1,player.shield))
		size = $*3/2
		local zoff = (pmo.height/3) - FixedMul(FixedDiv(size, player.shieldscale), pmo.height*2/7 * P_MobjFlip(pmo))
		if P_MobjFlip(pmo) < 0 then
			zoff = $ + pmo.height/2
		end
		if not (player.shieldbarrier and player.shieldbarrier.valid) then
			player.shieldbarrier = P_SpawnMobj(pmo.x, pmo.y, pmo.z + zoff, MT_GUARDORB)
			if player.shieldbarrier and player.shieldbarrier.valid then
				player.shieldbarrier.scale = size
				player.shieldbarrier.dispoffset = $+1
			end
		end
		if player.shieldbarrier and player.shieldbarrier.valid then
			player.shieldbarrier.blendmode = player.shieldfalloff and AST_ADD or AST_TRANSLUCENT
			player.shieldbarrier.target = pmo
			player.shieldbarrier.destscale = size
			player.shieldbarrier.colorized = true
			player.shieldbarrier.color = pmo.color
			local shakeintensity = 8
			local scaledRandom = do return FixedMul(P_RandomFixed(), pmo.scale) end
			if player.shieldshake then
				x = $ + (scaledRandom() - scaledRandom() * shakeintensity)
				y = $ + (scaledRandom() - scaledRandom() * shakeintensity)
				z = $ + (scaledRandom() - scaledRandom() * shakeintensity)
			end
			local x = pmo.x
			local y = pmo.y
			local z = pmo.z + zoff
			S.SafeMoveOrigin(player.shieldbarrier, x, y, z)
		end
	elseif player.shieldbarrier and player.shieldbarrier.valid then
		P_RemoveMobj(player.shieldbarrier)
	end
end

S.IsEnabled = function()
	if CBW_Battle and CBW_Battle.Console and CBW_Battle.Console.parrytoggle and CBW_Battle.Console.parrytoggle.value != 2 then
		return false
	end
	return enabled.value == 2 or (enabled.value and G_RingSlingerGametype())
end

local parryaction = nil
if CBW_Battle then
	parryaction = function(mo,doaction)
		local player = mo.player

		player.actionrings = 10
		player.actiontext = "Parry"

		if not(CBW_Battle.CanDoAction(player)) then
			return
		end
		if doaction == 1 then
			player.actiontext = ""
			player.shieldfalloff = player.shield
			player.shield = 0
			player.futureshield = -S.CV_maxshield.value -- guarantees guard break if parry is whiffed
			CBW_Battle.PayRings(player,player.actionrings)
			CBW_Battle.DoGuard(player)
			CBW_Battle.ApplyCooldown(player, TICRATE*3)
		end
	end
end

--the actual brain of this script
S.ThinkFrame = function()
	if not S.IsEnabled() then return end

	for player in players.iterate do
		if not (player and player.valid) then continue end

		if player.shield == nil then
			player.shield = 0
		end
		
		if not player.maxshield then
			player.maxshield = S.CV_maxshield.value
		elseif player.maxshield < S.CV_maxshield.value and not player.ignoremaxshieldscaling then
			player.maxshield = $+1
			player.shield = $+1
		elseif player.maxshield > S.CV_maxshield.value and not player.ignoremaxshieldscaling then
			player.maxshield = $-1
			if player.shield and player.shield > 1 then player.shield = $-1 end
		end
		
		if player.shieldshake then
			player.shieldshake = max(0,$-1)
		end
		if player.shieldhitstun then
			player.shieldhitstun = max(0,$-1)
		end

		if player.shieldfalloff then
			local smoothness = 20
			local nextframe = player.shieldfalloff/smoothness or 1
			player.shieldfalloff = max(0,$-nextframe)
		end

		if player.futureshield and not (player.guard and player.guard == 1) then
			local smoothness = 2
			local minimum = (player.futureshield < 0) and -1 or 1
			local nextframe = player.futureshield/smoothness or minimum
			player.futureshield = $-nextframe
			if S.changeShield(player, nextframe, true) == "broke" then
				player.futureshield = 0
			end
		end

		if not (player.perfecttics) then
			player.perfecttics = 0
		else
			if player.perfecttics > 0 then
				player.perfecttics = $-1
			else
				player.perfecttics = $+1
			end
		end
		if (player.mo and not P_IsObjectOnGround(player.mo)) or player.battle_atk then
			player.perfecttics = 0
		end
		
		if (player.isjettysyn or not player.mo) then
			player.shield = nil
		end
		if player.shield == nil then
			S.resetPlayerVars(player)
		end

		local guardframe
		local B = CBW_Battle
		if B and B.SkinVars[player.skinvars].guard_frame != nil then
			guardframe = B.SkinVars[player.skinvars].guard_frame
		else
			guardframe = 2
		end

		local pmo = player.mo
		if USE_SHITALAR and pmo and pmo.valid and pmo.state == S_PLAY_SHIELDSTUN and P_IsValidSprite2(pmo, SPR2_SHIT) then
			player.shielding = 0
		end
		
		--shield's up; start drain and set priority
		local nonbattlemodguardbutton = player.shieldbutton or BT_CUSTOM1
		local pressing_guard = B and B.PlayerButtonPressed(player,player.battleconfig_guard,true) or (player.cmd.buttons&nonbattlemodguardbutton and not B)
		local can_shield = pmo and pmo.valid and P_IsObjectOnGround(pmo)
		and not (pmo.state == S_PLAY_MELEE_LANDING or player.playerstate != PST_LIVE or player.guard == 1)
		and not (player.shieldcooldown or player.shieldstun or player.actionstate or player.isjettysyn or player.iseggrobo or pmo.battle_super)
		and not (B and (B.Timeout or B.Exiting or B.PreRoundWait()))
		
		if can_shield and (pressing_guard or player.shieldhitstun) then
			player.powers[pw_nocontrol] = max($,2)
			if not player.shielding then
				--just activated shield
				S_StartSound(pmo,S.CCV_sfx.value!=0 and sfx_grdon or sfx_grdonu)
				--apply some parry frames
				if S.CV_perfect.value and not (player.shieldfalloff) then
					player.perfecttics = S.CV_perfect.value
				end
			end
			if (player.shielding % S.CV_drain.value == 0) and not player.shieldhitstun then S.changeShield(player, -1, true) end
			pmo.state = S_PLAY_STND
			if P_IsValidSprite2(pmo, SPR2_GARD) then
				pmo.sprite2 = SPR2_GARD
			else
				pmo.sprite2 = SPR2_TRNS
				pmo.frame = guardframe
			end
			player.shielding = $+1
			player.skidtime = 0
			pmo.recoilthrust = nil
			player.weapondelay = $+1
			--spin cancelling nerf
			if player.pflags & PF_SPINNING and player.speed > pmo.scale and B and S.CV_lag.value then
				local ang = R_PointToAngle2(0,0,-pmo.momx,-pmo.momy)
				local time = (TICRATE/2) + (S.CV_lag.value*5)
				B.DoPlayerFlinch(player, time, ang, -player.speed/2, false)
			end
			--dashmode nerf
			player.dashmode = 0
			--action override
			if S.CV_parry.value then
				player.actionoverride = parryaction
			end
		else
			--not shielding; start regen when cooldown is over
			local canregen = pmo and P_IsObjectOnGround(pmo) and player.shield < player.maxshield
			local cantregen = player.shieldcooldown or player.tumble
			local regentics = S.CV_regen.value
			if player.dodgecooldown then
				regentics = $*2
				if not B then
					player.dodgecooldown = $-1
				end
			end
			if pmo and pmo.valid then
				local superflying = pmo.superflying or (pmo.battle_super and player.dodgecooldown)
				if player.shield and superflying and (leveltime % S.CV_superfly.value == 0) then
					S.changeShield(player, -1)
					player.shieldfalloff = 2
				elseif (canregen) and (leveltime % regentics == 0) and not (cantregen) then
					S.changeShield(player, 1)
				end
			end
			--just released shield
			if player.shielding and (not (pmo.battle_super)) and not (player.guard and player.guard == 1) then
				S_StartSound(pmo,S.CCV_sfx.value!=0 and sfx_grdoff or sfx_grdofu)
				player.shieldcooldown = S.CV_cooldown.value
				--apply some parry frames
				if S.CV_perfectrelease.value and not (player.shieldfalloff) then
					player.perfecttics = -S.CV_perfectrelease.value
				end
				--lag
				if B and S.CV_lag.value and player.speed > pmo.scale then
					local ang = R_PointToAngle2(0,0,-pmo.momx,-pmo.momy)
					B.DoPlayerFlinch(player, S.CV_lag.value*(player.speed/FRACUNIT)/5, ang, -player.speed*2/3, false)
				end
				--tapcost and stale
				if not (player.shieldfalloff) then
					local tapcost = S.CV_tapcost.value
					if player.dodgecooldown then
						tapcost = $*2
					end
					player.futureshield = $ and $+tapcost or tapcost 
					if S.CV_stale.value then
						player.dodgecooldown = $ or 0
						player.dodgecooldown = max($, S.CV_stale.value)
					end
				end
			elseif pmo and pmo.sprite2 == SPR2_TRNS
			and player.playerstate == PST_LIVE and player.shieldcooldown
			and not (pmo.battle_super or player.powers[pw_super])
			then
				pmo.sprite2 = SPR2_STND
				pmo.state = S_PLAY_WALK
			end
			player.shielding = 0
			player.shieldcooldown = $ and max($-1,0) or 0
			--remove action override
			if player.actionoverride and player.actionoverride == parryaction then
				player.actionoverride = nil
			end
		end
		
		--because tails's tails
		if player.powers[pw_nocontrol] and pmo and pmo.sprite2 == SPR2_TRNS and (player.followmobj) then
			P_SetMobjStateNF(player.followmobj,S_NULL)
		end
		
		--check if stunned to apply nocontrol
		if (player.powers[pw_flashing] > 1 and not player.shield == -1) or player.playerstate != PST_LIVE then
			player.shieldstun = 0
		end
		S.doStun(player)
						
		--self explanatory
		S.renderShield(player)
	end
end
addHook("ThinkFrame", S.ThinkFrame)

S.triggerFlight = function(player, value)
	local pmo = player.mo
	pmo.superflying = value
	if value then
		pmo.flags = $ | MF_NOGRAVITY
		player.pflags = $ &~ PF_SPINNING
		if P_IsObjectOnGround(pmo) or pmo.eflags & MFE_JUSTHITFLOOR then
			if (player.charflags & SF_MACHINE) then
				S_StartSound(pmo, sfx_beflap)
			else
				S_StartSound(pmo, sfx_s3ka0)
			end
			P_SetObjectMomZ(pmo, 2*FRACUNIT, false)
			player.pflags = $ | PF_JUMPDOWN | PF_JUMPED
		else
			S_StartSound(pmo, sfx_s3ka0)
		end
	else
		if (player.shield > 1) then
			S_StartSound(pmo, sfx_s3k64)
		else
			S_StartSound(pmo, sfx_ngskid)
		end
		pmo.flags = $ &~ MF_NOGRAVITY
		player.pflags = $ | PF_JUMPDOWN
		player.pflags = $ | PF_SPINDOWN

		if not (pmo.momz * P_MobjFlip(pmo) < pmo.scale * 8) then
			player.dodgecooldown = TICRATE/2 --keep draining for a bit to prevent cheese
		end
	end
	--anim
	if player.playerstate == PST_LIVE
	and pmo.battle_superstate == SS_SUPER
	and not (player.actionstate)
	then
		pmo.state = S_PLAY_SPRING
	end
end

S.handleSuperFlying = function()
	local B = CBW_Battle
	if not (B) then
		return
	end
	for p in players.iterate do
		local pmo = p.mo
		if pmo and pmo.battle_super and pmo.battle_superstate == SS_SUPER and p.shield > 0 and p.playerstate == PST_LIVE
		and not (p.actionstate)
		then
			-- trigger
			if B.ButtonCheck(p, p.battleconfig_guard) == 1 then
				if pmo.superflying or not S.CV_superfly.value then
					S.triggerFlight(p, false)
				else
					S.triggerFlight(p, true)
				end
			end
			-- thinker
			if pmo.superflying then
				--sprites (go my billion if statements)
				if pmo.customsuperflysprites then
					-- do nothing
				elseif p.charability == CA_THOK or p.charability == CA_JUMPTHOK or p.charability == CA_FLOAT then
					if not (pmo.state == S_PLAY_FLOAT or pmo.state == S_PLAY_FLOAT_RUN) then
						pmo.state = S_PLAY_FLOAT
					elseif pmo.state == S_PLAY_FLOAT and p.speed > p.runspeed then
						pmo.state = S_PLAY_FLOAT_RUN
					end
				elseif p.charability == CA_FLY then
					if not (pmo.state == S_PLAY_FLY or pmo.state == S_PLAY_RUN) then
						p.powers[pw_tailsfly] = 99*TICRATE
						pmo.state = S_PLAY_FLY
					elseif pmo.state == S_PLAY_FLY then
						p.exhaustmeter = FRACUNIT
						if p.speed > p.runspeed then
							pmo.state = S_PLAY_RUN
						end
					end
				elseif p.charability == CA_GLIDEANDCLIMB then
					if not (pmo.state == S_PLAY_SPRING or pmo.state == S_PLAY_GLIDE) then
						pmo.state = S_PLAY_SPRING
					elseif pmo.state == S_PLAY_SPRING and p.speed > p.runspeed then
						pmo.state = S_PLAY_GLIDE
					elseif pmo.state == S_PLAY_GLIDE then
						p.exhaustmeter = FRACUNIT
						if p.speed < p.runspeed then
							pmo.state = S_PLAY_SPRING
						end
					end
				else
					if not (pmo.state == S_PLAY_SPRING) then
						pmo.state = S_PLAY_SPRING
					end
				end
				--actual movement
				local momz = 0
				if p.cmd.buttons & BT_JUMP then
					p.cmd.buttons = $ &~ BT_JUMP
					momz = $+(FRACUNIT*3/2)
				end
				if p.cmd.buttons & BT_SPIN then
					p.cmd.buttons = $ &~ BT_SPIN
					momz = $-(FRACUNIT*3/2)
				end
				P_SetObjectMomZ(pmo, momz-(pmo.momz/16*P_MobjFlip(pmo)), true)
				--ground cancel
				if (P_IsObjectOnGround(pmo) or pmo.eflags & MFE_JUSTHITFLOOR)
				and not (p.pflags & PF_JUMPDOWN)
				then
					S.triggerFlight(p, false)
				end
			end
		elseif pmo and pmo.superflying then
			S.triggerFlight(p, false)
		end
	end
end
addHook("PreThinkFrame", S.handleSuperFlying) --on prethink so we can freely mess with inputs

S.doShieldHitVfx = function(player)
	local pmo = player.mo
	local maxs = player.maxshield or 100
	local size = (pmo.scale/maxs) * player.shield
	local zoff = (pmo.height/2)-(size*((pmo.height/2)/FRACUNIT)) --omg
	local sh = P_SpawnMobj(pmo.x, pmo.y, pmo.z + zoff, MT_THOK)
	if sh and sh.valid then
		sh.sprite = SPR_GSHI
		sh.frame = F|FF_TRANS90
		sh.scale = size
		sh.destscale = (player.shieldscale+size)+(pmo.scale*2)
		sh.scalespeed = sh.destscale/sh.tics
		sh.target = pmo
		sh.colorized = true
		sh.color = pmo.color
		sh.blendmode = AST_ADD or nil
	end
end

--if player would be damaged during shield
S.doShield = function(target,inflictor,source,damage,damagetype)
	if not (target and target.valid) return end
	if not ((inflictor and inflictor.valid) or (source and source.valid)) return end
	local p1 = target.player --player that took damage
	local p2 = (inflictor and inflictor.valid) and inflictor.player or nil --player that dealt damage
	if source and source.valid then p2 = source.player end
	
	if not p1 then return end --just to be extra sure ig
	
	--guard cases (how ironic)
	if (p1 and p2 and CBW_Battle and CBW_Battle.MyTeam(p1,p2) and CV_FindVar("friendlyfire").value < 1) then return end
	if S.CV_omnishield.value == 0 and not (target.player and (inflictor or source) and p2) and not (CBW_Battle and source and source.type == MT_SPARRINGDUMMY) then return end --target and source weren't players
	if (p2 and p2.isjettysyn == true) or p1.powers[pw_flashing] or p1.nodamage then return end --preventing taking shielddmg from the same attacks too quickly
	
	--assume it is a projectile by default
	local multiplier = 1
	if inflictor and inflictor.valid and (inflictor.flags2 & MF2_RAILRING) then multiplier = 3 end
	local bonus = inflictor and inflictor.valid and inflictor.blockable and S.CV_strbonus.value*inflictor.blockable or 0
	--player dealt damage directly, multiply outcome
	if p2 and inflictor and inflictor.valid and inflictor.player then
		if not (p1.mo and p2.mo and (p2.battle_atk or p2.actionstate)) then return end
		if not source and (p1.mo.z+p1.mo.height < p2.mo.z) or (p1.mo.z > p2.mo.z+p2.mo.height) then return end --height detection bandaid fix is required because... ?????
		multiplier = 2
		local atk = min(3, p2.battle_atk)
		bonus = S.CV_strbonus.value*atk
		if p1.perfecttics and p1.perfecttics > 0 then
			p2.powers[pw_nocontrol] = max($, TICRATE/2)
		end
	end

	--successfully parried an attack
	if p1.perfecttics then
		local positive = p1.perfecttics > 0
		p1.perfecttics = 0
		if CBW_Battle then
			p1.nodamage = max($, TICRATE)
			local nega = P_SpawnMobjFromMobj(source,0,0,0,MT_NEGASHIELD)
			S_StartSound(nega, sfx_shperf)
			nega.target = target
			nega.colorized = true
			if positive then
				nega.color = SKINCOLOR_SKY
			else
				nega.color = SKINCOLOR_GOLDENROD
			end
			return false
		else
			p1.powers[pw_flashing] = max($,TICRATE)
			local spark = P_SpawnMobjFromMobj(target,0,0,0,MT_SUPERSPARK)
			S_StartSound(spark, sfx_shperf)
			spark.scale = $*3
			return false
		end
	end

	--successfully shielded an attack
	if p1.shielding then
		local dmg = (S.CV_hitpenalty.value*multiplier)+bonus
		if inflictor and inflictor.valid and mobjinfo[inflictor.type].shielddamage then
			dmg = $+(mobjinfo[inflictor.type].shielddamage)/2
		end
		if inflictor and inflictor.valid and mobjinfo[inflictor.type].fixedshielddamage then
			dmg = mobjinfo[inflictor.type].fixedshielddamage
		elseif inflictor and inflictor.valid and mobjinfo[inflictor.type].shielddamage then
			dmg = $ + (mobjinfo[inflictor.type].shielddamage) /2
		end
		p1.shieldfalloff = min(dmg, p1.shield)
		p1.shieldshake = min(TICRATE,dmg-10)
		S.changeShield(p1, -dmg)
		if (p1.shield and p1.shield > 1) then
			p1.powers[pw_flashing] = max($,S.CV_inv.value*multiplier)
			if inflictor and inflictor.valid and mobjinfo[inflictor.type].fixedshieldflash then
				p1.powers[pw_flashing] = mobjinfo[inflictor.type].fixedshieldflash
			elseif inflictor and inflictor.valid and mobjinfo[inflictor.type].shieldflash then
				p1.powers[pw_flashing] = $ + (mobjinfo[inflictor.type].shieldflash) / 2
			end
		else
			p1.powers[pw_flashing] = max($,1)
			p1.shield = -1
		end
		if not (inflictor and inflictor.valid and inflictor.flags & MF_MISSILE) then
			p1.shieldhitstun = $ and max($,S.CV_hitstun.value) or S.CV_hitstun.value
		end
		
		if not p1.mo then return end

		local str3 = dmg >= p1.maxshield/2 or (p2 and p2.battle_atk and p2.battle_atk >= 2) or multiplier >= 3
		local str2 = dmg >= p1.maxshield/3 or multiplier >= 2
		
		--sfx
		if str3 then
			S_StartSound(p1.mo,sfx_grdstr)
		elseif str2 then
			S_StartSound(p1.mo,sfx_grdmed)
		else --unreachable for melee attacks
			S_StartSound(pmo,S.CCV_sfx.value!=2 and sfx_grdhit or sfx_barbrk)	
		end
		
		--vfx
		S.doShieldHitVfx(p1)

		--pushback
		if inflictor then
			local angle = R_PointToAngle2(p1.mo.x, p1.mo.y, inflictor.x, inflictor.y)
			P_Thrust(p1.mo, angle + ANGLE_180, S.CV_pushback.value*FRACUNIT)

			if p2 or inflictor.flags & MF_MISSILE then
				P_Thrust(inflictor, angle, S.CV_pushback.value*FRACUNIT)
			end
		end
		return false
	end
end
addHook("ShouldDamage", S.doShield, MT_PLAYER)

S.tookDamage = function(mo)
	S_StopSoundByID(mo, sfx_dizzyl)
	local p = mo.player
	if p then 
		p.shieldstun = 0
		if p.shield and p.maxshield and S.IsEnabled() and P_PlayerInPain(p) and not p.dontUseShield then
			p.futureshield = $ and $ + S.CV_pity.value or S.CV_pity.value
			local exceed = max(0,(p.shield+p.futureshield)-p.maxshield)
			p.futureshield = $ - exceed
		end
	end
end
addHook("MobjDamage", S.tookDamage, MT_PLAYER)

--commands
COM_AddCommand("shieldmod", function(player, ...)
	CONS_Printf(player, color+" Client commands: \128shieldmod shield_button shield_config shield_sfx")
	CONS_Printf(player, color+" Admin commands: \128sh_enabled sh_draindelay sh_regendelay sh_hitpenalty sh_tapcost sh_cooldown sh_inv sh_breakstun sh_hitstun sh_strbonus sh_perfect sh_max sh_selfbreak sh_omnishield sh_pity")
end)

S.str2btn = {}
local str2btn = S.str2btn
str2btn["jump"] = BT_JUMP
str2btn["spin"] = BT_SPIN
str2btn["fire"] = BT_ATTACK
str2btn["firenormal"] = BT_FIRENORMAL
str2btn["tossflag"] = BT_TOSSFLAG
str2btn["camleft"] = BT_CAMLEFT
str2btn["camright"] = BT_CAMRIGHT
str2btn["custom1"] = BT_CUSTOM1
str2btn["custom2"] = BT_CUSTOM2
str2btn["custom3"] = BT_CUSTOM3
str2btn["nextweapon"] = BT_WEAPONNEXT
str2btn["prevweapon"] = BT_WEAPONPREV
str2btn["weapon1"] = 1
str2btn["weapon2"] = 2
str2btn["weapon3"] = 3
str2btn["weapon4"] = 4
str2btn["weapon5"] = 5
str2btn["weapon6"] = 6
str2btn["weapon7"] = 7

COM_AddCommand("shield_button", function(player, ...)
	if player.battleconfig_guard then
		CONS_Printf(player,"Battlemod is loaded! Please use the command 'battleconfig_guard' instead.")
		return
	end
	if not(player and player.valid) then
		CONS_Printf(player,"Please wait until inside a game to use this command.")
		return
	end
	local args = {...}
	if not #args then
		CONS_Printf(player,'shield_button: default is "custom1"')
		CONS_Printf(player,"Valid arguments: jump, spin, fire, firenormal, tossflag, camleft, camright, custom1, custom2, custom3, nextweapon, prevweapon, weapon1, weapon2, weapon3, weapon4, weapon5, weapon6, weapon7")
	return end
	
	local flags = 0
	for n = 1, #args
		local a = args[n]
		local numtype = tonumber(a) 
		local strtype = str2btn[tostring(a)]
		if
		numtype and numtype < BT_CUSTOM3<<1  and numtype > 0 then
			flags = $|numtype
-- 			print("Set number argument "..numtype)
		elseif
		strtype != nil then
			flags = $|strtype
-- 			print('Converted string "'..tostring(a)..'" to number argument argument '..strtype)
		else
-- 			print('Error: argument "'..tostring(a)..'" could not be read')
		end
	end
	
	if flags != 0 then
		player.shieldbutton = flags
		player.shieldbuttontosave = ...
	end
end,0)

S.ConfigFunc = function(player, arg, silent)
	local filename = "client/lumyni/shield.cfg"
    local CONS_Printl = function(text)
        if not silent then CONS_Printf(player, text) end
    end
	--handle old file if we have one
	local oldfilename = "client/shield.cfg"
	local oldfile = io.openlocal(oldfilename, "r+")
	if oldfile then
		oldfile:write("THIS FILE IS OLD!! Feel free to delete it. The new one should be in: "..filename)
		oldfile:close()
	end
	--now we talkin'
    arg = $ and $:lower() or nil
    if (silent and silent != "silent") or not (arg == "load" or arg == "save") then
        CONS_Printl(color.."shield_config <load/save>: load from or save to shield's configuration file.")
    elseif (arg == "load") then
        local file = io.openlocal(filename, "r")
        if file then
            for line in file:lines() do COM_BufInsertText(player, line) end
            file:close()
            CONS_Printl(color.."Configuration has been loaded!")
        else
            CONS_Printl(color.."Failed to access (luafiles/"..filename.."). Perhaps it is missing? Make one with 'shield_config save'!")
        end
    elseif (arg == "save") then
        local file = io.openlocal(filename, "w")
        if file then
			if player.shieldbuttontosave then file:write("shield_button "..player.shieldbuttontosave.." 1\n") end
			file:write("shield_sfx "..S.CCV_sfx.value.." 1\n")
            file:close()
            CONS_Printl(color.."Configuration has been saved!")
        else
            CONS_Printl(color.."Failed to write file in luafiles/"..filename..". Perhaps that location requires special permissions?")
        end
    end
end
S.Config = COM_AddCommand("shield_config", S.ConfigFunc, COM_LOCAL)

--[[
S.AutoLoad = function(player)
    if not player.shieldloaded then
        COM_BufInsertText(player, "shield_config load silent")
        player.shieldloaded = true
    end
end
addHook("PlayerThink", S.AutoLoad) --i wish this was a "PlayerJoin" hook instead but idk how to use it so here it goes!!

S.AutoSave = function()
    if S.CCV_AutoSave.value then 
		COM_BufInsertText(consoleplayer, "shield_config save silent")
	end
end
addHook("GameQuit", S.AutoSave)
]]
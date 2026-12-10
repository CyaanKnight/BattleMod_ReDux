assert(not Lumy_Shield, "Loaded multiple instances of Shield")
rawset(_G, "Lumy_Shield", {})
local color = "\140"
local S = Lumy_Shield
local USE_SHITALAR = true

S.UniqueFreeslot = function(...)
	for _, asset in ipairs({...}) do
		if rawget(_G, asset) == nil then
			freeslot(asset)
		end
	end
end

S.UniqueFreeslot("sfx_grdon","sfx_grdoff","sfx_grdonu","sfx_grdofu","sfx_grdhit","sfx_grdmed","sfx_grdstr","sfx_shbrk","sfx_dizzy","sfx_dizzyl",
"S_PLAY_SHIELDSTUN", "MT_GUARDORB","S_GUARD_IDLE","S_GUARD_ACTIVE","SPR_GSHI")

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

--client, save-able options
S.CCV_x = CV_RegisterVar{
	name = "shield_x",
	flags = CV_SHOWMODIF,
	PossibleValue = {MIN = -999, MAX = 999},
	defaultvalue = 0,
}
S.CCV_y = CV_RegisterVar{
	name = "shield_y",
	flags = CV_SHOWMODIF,
	PossibleValue = {MIN = -999, MAX = 999},
	defaultvalue = 0,
}
S.CCV_meter = CV_RegisterVar{
	name = "shield_meter",
	flags = CV_SHOWMODIF,
	PossibleValue = {Off = 0, New = 1, Old = 2},
	defaultvalue = 1,
}
S.CCV_length = CV_RegisterVar{
	name = "shield_length",
	flags = CV_SHOWMODIF,
	PossibleValue = {MIN = 0, MAX = 5},
	defaultvalue = 3,
}
S.CCV_showpercentage = CV_RegisterVar{
	name = "shield_showpercentage",
	flags = CV_SHOWMODIF,
	PossibleValue = {Off = 0, On = 1},
	defaultvalue = 0,
}
S.CCV_AutoSave = CV_RegisterVar{
	name = "shield_autosave",
	flags = CV_SHOWMODIF,
	PossibleValue = {Off = 0, On = 1},
	defaultvalue = 1,
}
S.CCV_sfx = CV_RegisterVar{
	name = "shield_sfx",
	flags = CV_SHOWMODIF,
	PossibleValue = {Ultimate = 0, Melee = 1},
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
	defaultvalue = -6, --amount of shield lost when first tapping shield. meant to discourage spamming
	flags = CV_NETVAR,
	PossibleValue = {MIN = -999, MAX = 999}
}
S.CV_cooldown = CV_RegisterVar{
	name = "sh_cooldown",
	defaultvalue = 7, --self-explanatory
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
	defaultvalue = 7, --after blocking an attack, you can't let go from shield for this amount of frames or you will be stunned for the same amount of frames. meant to encourage proper timing rather than just holding shield and releasing when you want to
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
	defaultvalue = 4, --amount of frames you have to release shield after blocking an attack to get a perfect parry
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
				S.UniqueFreeslot("SPR2_SHIT")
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
			--CBW_Battle.ApplyCooldown(player,TICRATE)
			player.actionallowed = 0
			mo.skidtime = nil
			mo.recoilangle = nil
			mo.recoilthrust = nil
		end
	else
		player.shieldstun = 0
		if mo.state == S_PLAY_SHIELDSTUN then
			mo.state = S_PLAY_STND
			player.actionallowed = 1
		end
	end
	player.shieldstun = max(0,$-1)
end

S.shieldBreak = function(player) --player just broke their shield
	local B = CBW_Battle
	local pmo = player.mo
	S_StartSound(pmo,sfx_shbrk)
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
		local zoff = (pmo.height/3) - FixedMul(FixedDiv(size, player.shieldscale), pmo.height*2/7)
		if not (player.shieldbarrier and player.shieldbarrier.valid) then
			player.shieldbarrier = P_SpawnMobjFromMobj(pmo, 0, 0, zoff, MT_GUARDORB)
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

--the actual brain of this script
S.ThinkFrame = function()
	local enabled = enabled.value == 2 or (enabled.value and G_RingSlingerGametype())
	if CBW_Battle and CBW_Battle.Console and CBW_Battle.Console.parrytoggle and CBW_Battle.Console.parrytoggle.value != 2 then
		enabled = false --failsafe
	end
	if not enabled then return end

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

		if player.futureshield then
			local smoothness = 2
			local minimum = (player.futureshield < 0) and -1 or 1
			local nextframe = player.futureshield/smoothness or minimum
			player.futureshield = $-nextframe
			if S.changeShield(player, nextframe, true) == "broke" then
				player.futureshield = 0
			end
		end

		if not player.perfecttics then
			player.perfecttics = 0
		end
		player.perfecttics = max(0,$-1)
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
		if CBW_Battle and CBW_Battle.SkinVars[player.skinvars].guard_frame != nil then
			guardframe = CBW_Battle.SkinVars[player.skinvars].guard_frame
		else
			guardframe = 2
		end

		local pmo = player.mo
		if USE_SHITALAR and pmo and pmo.valid and pmo.state == S_PLAY_SHIELDSTUN and P_IsValidSprite2(pmo, SPR2_SHIT) then
			player.shielding = 0
		end
		
		--shield's up; start drain and set priority
		local nonbattlemodguardbutton = player.shieldbutton or BT_CUSTOM1
		local pressing_guard = CBW_Battle and CBW_Battle.PlayerButtonPressed(player,player.battleconfig_guard,true) or (player.cmd.buttons&nonbattlemodguardbutton and not CBW_Battle)
		if pmo and pmo.valid and P_IsObjectOnGround(pmo) and (pressing_guard or player.shieldhitstun) and not (pmo.state == S_PLAY_MELEE_LANDING)
		and not (player.shieldcooldown or player.shieldstun or player.playerstate != PST_LIVE or player.actionstate or player.isjettysyn or player.iseggrobo)
			player.powers[pw_nocontrol] = max($,2)
			if not player.shielding then
				player.futureshield = $ and $+S.CV_tapcost.value or S.CV_tapcost.value
				S_StartSound(player.mo,S.CCV_sfx.value and sfx_grdon or sfx_grdonu)
			end
			if (player.shielding % S.CV_drain.value == 0) and not player.shieldhitstun then S.changeShield(player, -1, true) end
			pmo.state = S_PLAY_STND
			pmo.sprite2 = SPR2_TRNS
			pmo.frame = guardframe
			player.shielding = $+1
			player.skidtime = 0
			player.weapondelay = $+1
		else
			--not shielding; start regen when cooldown is over
			local canregen = player.mo and P_IsObjectOnGround(player.mo)
			local cantregen = player.shieldcooldown or player.tumble
			if pmo and pmo.valid and (canregen) and (leveltime % S.CV_regen.value == 0) and not (cantregen)
				if player.shield < player.maxshield then S.changeShield(player, 1) end
			end
			--just released shield; apply some parry frames
			if player.shielding then
				S_StartSound(player.mo,S.CCV_sfx.value and sfx_grdoff or sfx_grdofu)
				player.shieldcooldown = S.CV_cooldown.value
				if S.CV_perfect.value and not (player.shieldfalloff) then
					player.perfecttics = S.CV_perfect.value
				end
			elseif pmo and pmo.sprite2 == SPR2_TRNS and player.playerstate == PST_LIVE and player.shieldcooldown and not player.powers[pw_super] then
				pmo.sprite2 = SPR2_STND
				pmo.state = S_PLAY_WALK
			end
			player.shielding = 0
			player.shieldcooldown = $ and max($-1,0) or 0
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

--if player would be damaged during shield
S.doShield = function(target,inflictor,source,damage,damagetype)
	if not (target and target.valid) return end
	if not ((inflictor and inflictor.valid) or (source and source.valid)) return end
	local p1 = target.player --player that took damage
	local p2 = (inflictor and inflictor.valid) and inflictor.player or nil --player that dealt damage
	if source and source.valid then p2 = source.player end
	
	if not p1 then return end --just to be extra sure ig
	
	--guard cases
	if (p1 and p2 and CBW_Battle and CBW_Battle.MyTeam(p1,p2) and CV_FindVar("friendlyfire").value < 1) then return end
	if S.CV_omnishield.value == 0 and not (target.player and (inflictor or source) and p2) and not (CBW_Battle and source and source.type == MT_SPARRINGDUMMY) then return end --target and source weren't players
	if (p2 and p2.isjettysyn == true) or p1.powers[pw_flashing] then return end --preventing taking shielddmg from the same attacks too quickly
	
	--assume it is a projectile by default
	local multiplier = 1
	if inflictor and inflictor.valid and (inflictor.flags2 & MF2_RAILRING) then multiplier = 3 end
	local bonus = inflictor and inflictor.valid and inflictor.blockable and S.CV_strbonus.value*inflictor.blockable or 0
	--player dealt damage directly, multiply outcome
	if p2 and inflictor and inflictor.valid and inflictor.player then
		if not (p1.mo and p2.mo and (p2.battle_atk or p2.actionstate)) then return end
		if not source and (p1.mo.z+p1.mo.height < p2.mo.z) or (p1.mo.z > p2.mo.z+p2.mo.height) then return end --height detection bandaid fix is required because... ?????
		multiplier = 2
		bonus = S.CV_strbonus.value*p2.battle_atk
	end

	--successfully parried an attack
	if p1.perfecttics then
		p1.perfecttics = 0
		if CBW_Battle and CBW_Battle.GuardFunc and CBW_Battle.GuardFunc.Parry then
			p1.guard = 1
			CBW_Battle.GuardFunc.Parry(target, inflictor, source, damage, damagetype)
			return false
		else
			p1.powers[pw_flashing] = max($,TICRATE)
			local spark = P_SpawnMobjFromMobj(target,0,0,0,MT_SUPERSPARK)
			spark.scale = $*3
			S_StartSound(target,sfx_cdpcm9)
			S_StartSound(target,sfx_s259)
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
			S_StartSound(p1.mo,sfx_grdhit)
		end
		
		--vfx
		local maxs = p1.maxshield or 100
		local size = (p1.mo.scale/maxs) * p1.shield
		local zoff = (p1.mo.height/2)-(size*((p1.mo.height/2)/FRACUNIT)) --omg
		local sh = P_SpawnMobj(p1.mo.x, p1.mo.y, p1.mo.z + zoff, MT_THOK)
		if sh and sh.valid then
			sh.sprite = SPR_GSHI
			sh.frame = F|FF_TRANS90
			sh.scale = size
			sh.destscale = (p1.shieldscale+size)+(p1.mo.scale*2)
			sh.scalespeed = sh.destscale/sh.tics
			sh.target = p1.mo
			sh.colorized = true
			sh.color = p1.mo.color
			sh.blendmode = AST_ADD or nil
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
		if p.shield and p.maxshield and enabled.value and not p.dontUseShield then
			p.futureshield = $ and $ + S.CV_pity.value or S.CV_pity.value
			local exceed = max(0,(p.shield+p.futureshield)-p.maxshield)
			p.futureshield = $ - exceed
		end
	end
end
addHook("MobjDamage", S.tookDamage, MT_PLAYER)

--visual indication
local exceedColor = 144
local warnColor = 32
local neutralColor = 0
local barColor, barEmptyColor, textColor
local commonFlags = V_SNAPTOBOTTOM|V_SNAPTOLEFT|V_PERPLAYER|V_HUDTRANS
local shakeintensity = 2

S.shieldMeter = function(d, p)
	local enabled = enabled.value == 2 or (enabled.value and G_RingSlingerGametype())
	if p.playerstate or p.spectator or stunned or not(enabled) then
		return
	end
	if p and S.CCV_meter.value and p.shield != nil and p.maxshield != nil and p.mo and p.mo.valid and not (p.dontUseShield or p.isjettysyn or p.iseggrobo) then
		local exceed = max(0,p.shield-p.maxshield)
		local falloff = p.shieldfalloff or 0 --got hit?

		--meter
		if p.shield < (p.maxshield/5) and (leveltime % 10 >= 5) then
			--getting low
			barColor = warnColor
			textColor = "\133"
		else
			--neutral
			barColor = neutralColor
			textColor = p.shield < (p.maxshield/10) and "\130" or "\128"
			if exceed then textColor = "\136" end
		end
		--too low
		if p.shield < (p.maxshield/10) and (leveltime % 10 >= 5) then
			barEmptyColor = 47
		else
			barEmptyColor = 31
		end

		local x = S.CCV_x.value+4
		local y = S.CCV_y.value+186
		--shake
		local shieldbroken = p.shieldstun and not(p.mo.state == S_PLAY_SHIELDSTUN)
		if shieldbroken or p.shieldshake then
			x = $ + d.RandomRange(-shakeintensity, shakeintensity)
			y = $ + d.RandomRange(-shakeintensity, shakeintensity)
		end
		
		local smal = (S.CCV_meter.string and S.CCV_meter.string == "Old") and 4 or 2
		local mult = 1
		if S.CCV_length.value then smal = 5-S.CCV_length.value end
		if smal == 0 then
			smal = 1
			mult = 2
		end
		exceed = $*mult/smal
		falloff = $*mult/smal
		local displayshield = p.shield*mult/smal
		if p.shieldstun and (p.mo and not P_IsObjectOnGround(p.mo)) and p.shield <= 5 then displayshield = 0 end -- :3

		local height = (p.maxshield or 100)*mult/smal
		y = $-height
		local width = 5
		local nobar = (S.CCV_length.value == 0)
		
		if not nobar then
			if S.CCV_meter.string == "Old" then
				barColor = $+1
				d.drawFill(x+0, y, 8, height, commonFlags|barColor+1) --current value (fill)
				d.drawFill(x+2, y, 4, height, commonFlags|barColor) --current value2 (fill)
				d.drawFill(x+0, y, 8, height-displayshield, commonFlags|barEmptyColor) --max value (empty)
				d.drawFill(x+2, y, 4, height-displayshield, commonFlags|barEmptyColor-2) --max value2 (empty)
				d.drawFill(x+0, y-exceed, 8, exceed, commonFlags|exceedColor+1) --extra
				d.drawFill(x+2, y-exceed, 4, exceed, commonFlags|exceedColor) --extra2
				d.drawFill(x+0, y-falloff-displayshield+height, 8, falloff, commonFlags|warnColor+1) --falloff
				d.drawFill(x+2, y-falloff-displayshield+height, 4, falloff, commonFlags|warnColor) --falloff2
			else
				local y2 = y-1
				local x2 = x+1
				local pixel = splitscreen and 2 or 1
				--the background
				for i = 0, width+2 do
					local len = i==0 and height+pixel or pixel
					if i == width+2 then len = height-3 end
					d.drawFill(x2+i-1, y2+i-2, 1, len, commonFlags|barEmptyColor-i)
				end
				--the bar
				for i = 0, width do
					d.drawFill(x2+i, y2+i, 1, height, commonFlags|barColor+i)
					d.drawFill(x2+i, y2+i, 1, height-displayshield, commonFlags|barEmptyColor-i)
					d.drawFill(x2+i, y2+i-exceed, 1, exceed, commonFlags|exceedColor+i)
					d.drawFill(x2+i, y2+i-falloff-displayshield+height, 1, falloff, commonFlags|warnColor+i)
				end
				--the lil subdivision things
				for i2 = 0, height do
					if i2>0 and i2 < height and i2 % (20*mult/smal) == 0 then
						for i = 0, width do
							d.drawFill(x2+i, y2+i+i2, 1, pixel, commonFlags|barEmptyColor)
						end
					end
				end
			end
		end
		d.draw(x+1,y-2+height,d.cachePatch("PARRYBT"),commonFlags)
		if (S.CCV_showpercentage.value or nobar) then
			local text = displayshield > 0 and p.shield or "0"
			d.drawString(x+4, y+height, textColor+text, commonFlags, "small-center")
		end
	end
end
hud.add(S.shieldMeter, "game")

--commands
COM_AddCommand("shieldmod", function(player, ...)
	CONS_Printf(player, color+" Client commands: \128shieldmod shield_button shield_meter shield_length shield_showpercentage shield_x shield_y shield_config")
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
            file:write("shield_x "..S.CCV_x.value.." 1\n")
            file:write("shield_y "..S.CCV_y.value.." 1\n")
			file:write("shield_meter "..S.CCV_meter.value.." 1\n")
			file:write("shield_length "..S.CCV_length.value.." 1\n")
			file:write("shield_showpercentage "..S.CCV_showpercentage.value.." 1\n")
			if player.shieldbuttontosave then file:write("shield_button "..player.shieldbuttontosave.." 1\n") end
			file:write("shield_sfx "..S.CCV_sfx.value.." 1\n")
			file:write("shield_autosave "..S.CCV_AutoSave.value.." 1\n")
            file:close()
            CONS_Printl(color.."Configuration has been saved!")
        else
            CONS_Printl(color.."Failed to write file in luafiles/"..filename..". Perhaps that location requires special permissions?")
        end
    end
end
S.Config = COM_AddCommand("shield_config", S.ConfigFunc, COM_LOCAL)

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
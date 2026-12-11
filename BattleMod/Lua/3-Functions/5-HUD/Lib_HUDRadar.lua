--HUD_ScanRadar.lua originally from CBW_Chaos
local B = CBW_Battle
local D = B.Diamond
local R = B.Ruby
local F = B.CTF
local A = B.Arena
local CP = B.ControlPoint
local CV = CBW_Battle.Console

B.clamp = function(num, minimum, maximum)
	return min(maximum, max(num, minimum))
end

local cv_fov = CV_FindVar("fov")
local cv_glshearing = CV_FindVar("gr_shearing")

local l_angle = 0
local l_aiming = 0

/*
	Code updated in Lua by GenericHeroGuy for libSG
	Ported to C by NepDisk and acutally made to work and fixed by Indev!(Thanks so much!)
	Badly uncapped in C by GenericHeroGuy
	original code by Lat'
	Code from SRB2Kart Saturn, retranslated to Lua with some edits by luigi budd/epix, jisk and lugent
*/

B.screentransform = function(vid,p,cam, point, props)
	props = $ or {}
	local hofs = props.hofs or 0
	local dontclip = props.dontclip or false -- Dont make `result.offscreen = false` when the result goes off screen dimensions
	local interpmobj = props.interpmobj or false -- (SRB2-edit only) (WIP) Interpolates mobj state for "uncapped game" HUDs
	local noscalestart = props.noscalestart or false -- Returns positions for patches with V_NOSCALESTART
	local anglecliponly = props.anglecliponly or false -- Only clips the result if angle checks fail. Does not clip to screen dimensions.
	local centered = props.centered or false -- Centers to the object's middle (mo.z + mo.height/2)
	local viewoverride = props.viewoverride
	local my_fov = (cv_fov.value) + (p.fovadd)

	local x,y,scale
	local targx,targy,targz

	local dist
	local distfact
	local offset

	local xres,yres
	local fov, viewroll

	local onscreen = true
	if not (p and p.valid and point) then
		onscreen = false
		return {x=0,y=0,onscreen=onscreen}
	end

	targx = point.x
	targy = point.y
	targz = point.z

	local isMobj = type(point) == "userdata" and userdataType(point) == "mobj_t"
	if isMobj and centered then
		targz = $ + point.height / 2
	end

	local camAngle = cam.angle
	local camAiming = cam.aiming
	local camPos = {x = cam.x, y = cam.y, z = cam.z}
	if (not cam.chase) then -- in first-person
		if (SUBVERSION < 16) then --assuming camera fix was merged into 2.2.16, and we're on 2.2.15
			local m = p.realmo
			camPos = {x = m.x, y = m.y, z = p.viewz}
			
			if not P_IsLocalPlayer(p) 
			or (splitscreen or not multiplayer) then
				camAngle = m.angle
				camAiming = p.aiming
			else
				camAngle = l_angle
				camAiming = l_aiming
			end
		end
	end
	if (p.awayviewmobj and p.awayviewmobj.valid and p.awayviewtics > 0) then
		local away = p.awayviewmobj
		--not on our camera?
		do --if not (away.x == camPos.x and away.y == camPos.y and away.z + 20*FU == camPos.z)
			camPos = {x = away.x, y = away.y, z = away.z + 20*FU}
			camAngle = away.angle
			camAiming = p.awayviewaiming
		end
	end
	if viewoverride ~= nil then
		if viewoverride.angle ~= nil then
			camAngle = viewoverride.angle
		end
		if viewoverride.aiming ~= nil then
			camAiming = viewoverride.aiming
		end
		if viewoverride.x ~= nil then
			camPos.x = viewoverride.x
		end
		if viewoverride.y ~= nil then
			camPos.y = viewoverride.y
		end
		if viewoverride.z ~= nil then
			camPos.z = viewoverride.z
		end
	end
	
	local angdiff = camAngle - R_PointToAngle2(camPos.x,camPos.y, targx,targy)
	
	-- Clean up illegal angle!
	if (angdiff == INT32_MIN) then
		angdiff = INT32_MAX
	end
	
	x = angdiff

	distfact = cos(x)
	if distfact == 0 then distfact = 1; end
	if not (abs(x) < ANGLE_90) then
		onscreen = false
	end

	if noscalestart then
		xres = (vid.width()) << (FRACBITS-1)
		yres = (vid.height()) << (FRACBITS-1)
	else
		xres = (vid.width()/vid.dupx()) << (FRACBITS-1)
		yres = (vid.height()/vid.dupy()) << (FRACBITS-1)
	end
	fov = FixedDiv(xres, tan(FixedAngle(my_fov/2)))
	viewroll = (p and p.valid) and p.viewrollangle or 0

	-- flipping
	local targflip = (point.eflags and point.eflags & MFE_VERTICALFLIP)
	local scrflip = (p.pflags & PF_FLIPCAM) and (p.realmo.eflags & MFE_VERTICALFLIP)

	-- Y coordinate
	-- getting the angle difference here is a bit more involved...
	-- start by getting the height difference between the camera and target
	y = camPos.z - targz
	if (targflip) then
		local height = point.height or 0
		y = $ - ((height * 2) / 3)-- for some reason needs to be divided by "1.5" idk
	end
	if (hofs) then
		y = $ - (targflip and -hofs or hofs)
	end

	dist = R_PointToDist2(camPos.x,camPos.y, targx,targy)

	local opengl = vid.renderer() == "opengl"
	if opengl and (cv_glshearing.value == 1
	or (cv_glshearing.value == 2 and cam.chase)) then
		opengl = false
	end

	if (opengl) then
		local yang = R_PointToAngle2(0,0, dist,y) -- not perspective
		x = FixedMul(x, cos(yang)) -- perspective
		y = -camAiming - FixedDiv(yang, distfact)

		if not (abs(y) < ANGLE_90) then
			onscreen = false
		end
		if splitscreen then
			y = $ + ($/4)
		end
		if scrflip then
			y = -$
		end
		y = FixedMul(tan(-y), fov) + yres -- project the angle to get our final Y coordinate
		dist = R_PointToDist2(0, 0, R_PointToDist2(targx,targy,camPos.x,camPos.y), targz - camPos.z)
	else
		local fovratio = FixedDiv(90*FU, 180*FU - FixedMul(my_fov, 4*FU/3)-FU*-30)
		y = FixedDiv(y, FixedMul(dist or 1,distfact) or 1)
		if scrflip then
			y = -y
		end
		if y ~= INT32_MIN then
			y = FixedMul(FixedDiv(y, fovratio), xres) + yres
		end
		offset = FixedMul(tan(camAiming), xres)

		if splitscreen then
			offset = 17*$/120
		end
		offset = FixedDiv($, fovratio)
		if (scrflip) then
			offset = -$
		end
		y = $ + offset
	end

	dist = FixedMul($, FixedDiv(my_fov, 90*FU))
	scale = FixedDiv(yres, dist + 1) * 3/2

	-- project the angle to get our final X coordinate
	x = FixedMul(tan(x), fov)
	if splitscreen then
		x = ($/2) + (x/8)
	end
	x = $ + xres

	/*
	if viewroll
		local tempx = x
		x = FixedMul(cos(viewroll), tempx) - FixedMul(sin(viewroll), y)
		y = FixedMul(sin(viewroll), tempx) + FixedMul(cos(viewroll), y)
	end
	*/

	-- adjust coords for splitscreen
	if splitscreen then
		y = y >> 1
		if (p == secondarydisplayplayer) then
			y = $ + yres
		end
	end
	if not noscalestart then
		x = $ - ((vid.width()/vid.dupx()) - BASEVIDWIDTH) << (FRACBITS - 1)
		y = $ - ((vid.height()/vid.dupy()) - BASEVIDHEIGHT) << (FRACBITS - (splitscreen and 2 or 1))
	end
	
	-- now clip in screenspace
	if not dontclip then
		if abs(angdiff) > FixedAngle(my_fov) then
			onscreen = false
		end
		if x < 0 or x > (2*xres) then
			onscreen = false
		end
		if y < 0 or y > (2*yres) then
			onscreen = false
		end
	elseif anglecliponly then
		if abs(angdiff) > FixedAngle(my_fov) then
			onscreen = false
		end
	end
	
	return {x = x, y = y, scale = scale, onscreen = onscreen,
		camAngle = camAngle,
		camAiming = camAiming,
		camPos = camPos,
	}
end

-- sorry for the hook, this is a proof of concept after all :)
addHook("PlayerCmd", function(player, cmd)
	l_angle = cmd.angleturn*FU
	l_aiming = cmd.aiming*FU
end)

B.RadarHUD = function(v, player, cam)
	local pmo = player.realmo
	
	if not (pmo)
	or not (pmo.valid)
	or not B.Console.FindVarString("battleconfig_hud", {"New", "Minimal"})
	or splitscreen
		return
	end
	
	for r = 1, 8 do
		local t = {}
		local scale = FRACUNIT/2
		local trans = V_10TRANS
		local fade = 0
		local fade2 = 0
		local patch
		local patch_clamped
		local patch_arrow
		local allow_clamp = true
		local center = false
		local yoff = false
		local float = false
		local color = nil
		local flags = V_PERPLAYER
		local colormap = TC_RAINBOW
		
		--Goal
		if r == 1 or r == 2
			if r == 1 and R.RedGoal
				table.insert(t, R.RedGoal)
			end
			if r == 2 and R.BlueGoal
				table.insert(t, R.BlueGoal)
			end
			scale = FRACUNIT/6
			
			if (R.ID and R.ID.valid and R.ID.target and R.ID.target.valid and R.ID.target.player)
				local runner_team = R.ID.target.player.ctfteam
				
				if (r != runner_team)
					if (consoleplayer and consoleplayer.spectator) or (runner_team == displayplayer.ctfteam)
						patch = v.cachePatch("RAD_GOAL2")
					else
						patch = v.cachePatch("RAD_DEFEN")
					end
				else
					patch = v.cachePatch("RAD_NO")
					trans = V_70TRANS
					scale = FRACUNIT/7
				end
			else
				continue
				--patch = v.cachePatch("RAD_GOAL1")
				--trans = V_40TRANS
			end
			center = true
			float = true
			allow_clamp = false
		end
		--Red Flag
		if r == 3
			if not (
				(F.RedFlag and F.RedFlag.valid and not(F.RedFlag.flags2 & MF2_DONTDRAW) and (F.RedFlag.state ~= S_RUBYPORTAL))
			) then
				continue
			end
			table.insert(t,F.RedFlag)
			fade = V_40TRANS
			fade2 = V_60TRANS
			local ringin = player.ctfteam == 1 and (player.gotmaxrings or player.gotcrystal)
			/*if B.BankGametype() then
				patch_clamped = v.cachePatch("RAD_RING1")
				patch = v.cachePatch("RAD_RING2")
				if ringin then
					patch = v.cachePatch("RAD_RINGIN1")
				end
			else*/
				patch = v.cachePatch("RAD_FLAG")
			--end
			color = (ringin and leveltime%11<5) and SKINCOLOR_GOLDENROD or B.GetFlagColor(1)
			center = true
		end
		--Blue Flag / Bank
		if r == 4
			if not (
				(F.BlueFlag and F.BlueFlag.valid and not(F.BlueFlag.flags2 & MF2_DONTDRAW) and (F.BlueFlag.state ~= S_RUBYPORTAL))
			) then
				continue
			end
			table.insert(t,F.BlueFlag)
			fade = V_40TRANS
			fade2 = V_60TRANS
			local ringin = player.ctfteam == 2 and (player.gotmaxrings or player.gotcrystal)
			flags = $|V_FLIP
			/*if B.BankGametype() then
				patch_clamped = v.cachePatch("RAD_RING1")
				patch = v.cachePatch("RAD_RING2")
				if ringin then
					patch = v.cachePatch("RAD_RINGIN1")
					flags = $ & ~V_FLIP
				end
			else*/
				patch = v.cachePatch("RAD_FLAG")
			--end
			color = (ringin and leveltime%11<5) and SKINCOLOR_SUPERGOLD2 or B.GetFlagColor(2)
			center = true
		end
		--Ruby
		if r == 5
			if B.Timeout or not (R.ID and R.ID.valid) then continue end
			table.insert(t,R.ID)
			fade = V_40TRANS
			fade2 = V_60TRANS
			patch_clamped = v.cachePatch("RAD_RUBY1")
			patch = v.cachePatch("RAD_RUBY2")
			color = R.ID.color
			scale = FRACUNIT / 2
			center = true
		end
		--Bounty
		if r == 6
			if not (A.Bounty and A.Bounty.mo and A.Bounty.mo.valid) then continue end
			table.insert(t,A.Bounty.mo)
			fade = V_40TRANS
			fade2 = V_60TRANS
			patch = v.cachePatch("RAD_CROWN")
			if B.CPGametype() then color = SKINCOLOR_SILVER end
			scale = FRACUNIT / 6
			center = true
		end
		--Topaz
		if r == 7
			if not (D.Diamond and D.Diamond.valid) then continue end
			table.insert(t,(D.Diamond.target and D.Diamond.target.valid) and D.Diamond.target or D.Diamond)
			fade = V_40TRANS
			fade2 = V_60TRANS
			patch_clamped = v.cachePatch("RAD_TOPAZ1")
			patch = v.cachePatch("RAD_TOPAZ2")
			scale = FRACUNIT / 2
			center = true
		end
		--Capture Point
		if r == 8 then
			if not (
				(CP.Mode and CP.ID and CP.ID[CP.Num] and CP.ID[CP.Num].valid and (CP.Active or CP.Timer and CP.Timer <= 10*TICRATE))
				or D.ActivePoint
			) then
				continue
			end
			local mobj = D.ActivePoint or CP.ID[CP.Num]
			table.insert(t,mobj)
			fade = V_40TRANS
			fade2 = V_60TRANS
			if CP.Timer and not (D.Diamond and D.Diamond.valid and D.Diamond.target) then
				patch_clamped = v.cachePatch("RAD_LOCK1")
				patch = v.cachePatch("RAD_LOCK2")
			else
				if mobj and mobj.valid then
					patch_clamped = v.cachePatch("RAD_CP1")
					patch = v.cachePatch("RAD_CP2")
					color = mobj.color
					colormap = TC_DEFAULT
				end
			end
			scale = FRACUNIT / 2
			center = true
		end
		
		--Get camera info
		local xx = cam.x
		local yy = cam.y
		local zz = cam.z
		local angle = 0
		local aiming = cam.aiming
		if player.playerstate == PST_LIVE
			angle = cam.angle
			if (player.spectator or not cam.chase)--Use the realmo coordinates when not using chasecam
				xx = pmo.x
				yy = pmo.y
				zz = pmo.z
				angle = player.cmd.angleturn<<FRACBITS
				aiming = player.cmd.aiming<<FRACBITS
			end
		end
		
		for n = 1, #t do
			local mo = t[n]
			if not(mo.valid and mo.health) continue end
			local yoffset = 0
			if center
				yoffset = mo.height / 2
			elseif yoff
				yoffset = yoff
			end
			if float
				yoffset = $ + (64 * FRACUNIT)
			end
			
			--Calculate
			
			local result = B.screentransform(v, player, camera, {x=mo.x, y=mo.y, z=mo.z + yoffset})
			local dx, dy, ds, clampedv, clampedh 

			dx = result.x
			dy = result.y 
			ds = result.scale

			--Check distance
			local final_trans = trans
			local final_patch = patch
			local dist = R_PointToDist(mo.x,mo.y)
			local clampscale = true
			local did_clamp = false
			
			if (clampedv or clampedh)
				if not allow_clamp
					continue
				end
				if (patch_clamped)
					final_patch = patch_clamped
					did_clamp = true
				end
			else
				if dist < pmo.scale * 2040
					if fade and not patch_arrow
						continue
					end
					--Don't draw arrows for items that aren't in our view
					if patch_arrow and P_CheckSight(pmo, mo)
						final_trans = 0
						final_patch = patch_arrow
						color = nil
						clampscale = false
					end
				elseif dist < pmo.scale * 2544
					if fade2
						final_trans = fade2
					end
				elseif dist < pmo.scale * 3048
					if fade
						final_trans = fade
					end
				end
			end
			
			--Clamped objects lose scale
			if clampscale
				ds = min(FRACUNIT*2/3, ds)
			end

			local final_scale = max(1, scale + ds)
			
            --Finally draw the damn thing
			if color == 0
				color = nil
			end
			--[[
			if clampedh == 2 then
				dx = $-(final_scale*12) --ugh
			end
			]]
			-- Bias big clamped patches to the left based on how large they are
			if not did_clamp then
				-- Define the range for interpolation
				local height_min = 30
				local height_max = 90

				-- Calculate the weight factor (t) for interpolation
				local t = 0
				if final_patch.height > height_min and final_patch.height < height_max then
					t = FixedDiv(final_patch.height - height_min, height_max - height_min)
				elseif final_patch.height >= height_max then
					t = FRACUNIT
				end

				-- Calculate the interpolated offsets
				local dx1 = (final_patch.width * 2 / 7) * FRACUNIT
				local dy1 = (final_patch.height * 2 / 3) * FRACUNIT
				local dx2 = (final_patch.width / 8) * FRACUNIT
				local dy2 = (final_patch.height / 2) * FRACUNIT
			
				dx = $ - FixedMul(dx1, t) - FixedMul(dx2, FRACUNIT - t)
				dy = $ - FixedMul(dy1, t) - FixedMul(dy2, FRACUNIT - t)
			end
			v.drawScaled(dx, dy, final_scale, final_patch, final_trans|flags, color and v.getColormap(colormap, color))
		end
	end
end
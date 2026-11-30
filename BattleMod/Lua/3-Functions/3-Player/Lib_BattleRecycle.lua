
local function getActivePlayers()

    local player_list = {}

    for player in players.iterate do
        if not(
            player and 
            player.mo and 
            player.mo.valid and
            player.playerstate == PST_LIVE and
            not(player.spectator) and
            not(player.mo.battle_super) and
            not(player.powers[pw_super])
        ) then
            continue
        end

        table.insert(player_list, player)
    end

    if not(player_list or #player_list) then
        return nil
    end

    return player_list
end

function A_RecycleShields(actor)

    local culprit = (actor and actor.valid and actor.player) or nil

    -- Grab players
    local playerlist = getActivePlayers()

    local one_player = (#playerlist <= 1)
    local two_players = (#playerlist == 2)

    if one_player then
        if culprit then
            S_StartSound(culprit, sfx_lose)
            return
        end
    end

    -- Grab Shields
    local shieldlist = {}

    for i = 1, #playerlist do
        local player = playerlist[i]
        shieldlist[i] = player.powers[pw_shield]
    end

    -- Shuffle Shields
    local newshields = {}

    -- Hardcoded swap for 2 players
    if two_players then
        newshields[2] = shieldlist[1]
        newshields[1] = shieldlist[2]
    else
        for i = 1, #playerlist do

            local shieldkey = P_RandomRange(1, #shieldlist)
            local shieldpick = shieldlist[shieldkey]

            local player = playerlist[i]


            newshields[i] = shieldpick

            table.remove(shieldlist, shieldkey)
        end
    end

    -- Apply shuffled shields
    for i = 1, #playerlist do

        local player = playerlist[i]

        player.powers[pw_shield] = newshields[i]
        P_SpawnShieldOrb(player)
		P_FlashPal(player, PAL_RECYCLE, 10)
    end

    S_StartSound(nil, sfx_gravch)
end

states[S_RECYCLER_ICON2].action = A_RecycleShields

COM_AddCommand("s", function(player)

    P_SpawnMobjFromMobj(player.mo,0,0,0,MT_RECYCLER_BOX)
end)
mobjinfo[freeslot("MT_FAKERING")] = {
    doomednum = -1,
    spawnstate = S_RING,
    spawnhealth = 1000,
    deathstate = S_SPRK1,
    deathsound = sfx_itemup,
    radius = 16*FRACUNIT,
    height = 24*FRACUNIT,
    flags = MF_NOCLIPHEIGHT|MF_SLIDEME|MF_BOUNCE
}

addHook("MobjThinker", function(mo)
    if mo and mo.valid then
        if leveltime & 1 then
            mo.flags2 = $|MF2_DONTDRAW
        else
            mo.flags2 = $ & ~MF2_DONTDRAW
        end
    end
end, MT_FAKERING)
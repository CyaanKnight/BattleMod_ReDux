
local force = CV_RegisterVar({
	name = "force_scrambleonchange",
	defaultvalue = 1,
	flags = CV_NETVAR,
	PossibleValue = CV_OnOff
})

local scrambleprep = false
addHook("MapLoad", function()
	scrambleprep = false
end)
addHook("IntermissionThinker", function()
	if consoleplayer != nil and consoleplayer != server return end
	if scrambleprep == false
		if force.value then
			COM_BufInsertText(server, "scrambleonchange 1")
		end
		scrambleprep = true
	end
end)
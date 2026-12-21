ramp.RegisterCommand('run', function(source, args, rawCommand)
	RunCode('lua', rawCommand:sub(5))
end, true)

ramp.RegisterCommand('runjs', function(source, args, rawCommand)
	local res, err = RunCode('js', rawCommand:sub(7))
	print(err or res)
end, true)

ramp.RegisterCommand('crun', function(source, args, rawCommand)
	if not source or source == 0 then
		return
	end

	ramp.TriggerClientEvent('runcode:gotSnippet', source, -1, 'lua', rawCommand:sub(6))
end, true)

ramp.RegisterNetEvent('runcode:gotResult', function(id, res, err)
	print(('%s: %s'):format(ramp.GetPlayerName(source) or source, tostring(err or res)))
end)

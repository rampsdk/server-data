ramp.AddEventHandler('playerJoining', function(name)
    print(('%s joined as #%d'):format(name, source))
    ramp.TriggerClientEvent('hello:welcome', source, ('Welcome %s!'):format(name))
end)

ramp.RegisterNetEvent('hello:ping', function(sent)
    local player = source
    ramp.TriggerClientEvent('hello:pong', player, sent, ramp.GetGameTimer())
end)

ramp.RegisterCommand('hello', function()
    print(('hello from the console to %d player(s)'):format(#ramp.GetPlayers()))
end)

exports('greeting', function(name)
    return ('Hello %s'):format(name)
end)

ramp.RegisterCommand('hellocar', function(_, args)
    local player = tonumber(args[1])
    if not player then
        return print('hellocar <player id> [model]')
    end
    ramp.TriggerClientEvent('hello:car', player, args[2] or 'buffalo')
end)

ramp.RegisterNetEvent('hello:welcome', function(text)
    print(text)
    -- TriggerServerEvent(...) works too: ramp. just makes it clear the function comes from RAMP
    ramp.TriggerServerEvent('hello:ping', ramp.GetGameTimer())
end)

ramp.RegisterNetEvent('hello:pong', function(sent)
    local ped = natives.PLAYER_PED_ID()
    -- GetEntityCoords(ped, false) works too: natives. just makes it clear the function comes from the game
    local at = natives.GET_ENTITY_COORDS(ped, false)
    print(('pong after %d ms, standing at %.1f %.1f %.1f'):format(ramp.GetGameTimer() - sent, at.x, at.y, at.z))
end)

ramp.RegisterNetEvent('hello:car', function(model)
    local ped = natives.PLAYER_PED_ID()
    local at = natives.GET_ENTITY_COORDS(ped, false)
    local heading = natives.GET_ENTITY_HEADING(ped)
    local spot = {x = at.x - math.sin(heading) * 4, y = at.y + math.cos(heading) * 4, z = at.z}
    local car = ramp.SpawnVehicle(model, spot, heading)
    print(car and ('%s spawned at %.1f %.1f %.1f'):format(model, spot.x, spot.y, spot.z) or ('%s could not be spawned'):format(model))
end)

local GameMaxWanted = 6

ramp.CreateThread(function()
    while true do
        natives.SET_MAX_WANTED_LEVEL(0)
        natives.SET_CREATE_RANDOM_COPS(false)
        ramp.Wait(0)
    end
end)

ramp.AddEventHandler('onClientResourceStop', function(name)
    if name ~= ramp.GetCurrentResourceName() then return end
    natives.SET_MAX_WANTED_LEVEL(GameMaxWanted)
    natives.SET_CREATE_RANDOM_COPS(true)
end)

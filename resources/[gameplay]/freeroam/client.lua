local spawnPoint = exports.spawnmanager:addSpawnPoint({ x = -2352.7, y = -5522.4, z = 7.0, heading = 0.0 })

exports.spawnmanager:setAutoSpawn(true)
exports.spawnmanager:forceRespawn()

ramp.AddEventHandler('onResourceStop', function(name)
    if name ~= ramp.GetCurrentResourceName() then return end
    exports.spawnmanager:setAutoSpawn(false)
    exports.spawnmanager:removeSpawnPoint(spawnPoint)
end)

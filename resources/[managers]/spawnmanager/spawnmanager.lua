local spawnPoints = {}

local autoSpawnEnabled = false
local autoSpawnCallback

local fadeTag = ramp.GetHashKey('spawnmanager')

local function fadeOut(duration)
    natives.SCREEN_FADE_OUT_TAGGED(fadeTag, duration, 0, 0, 0, false, 0, 21)
end

local function fadeIn(duration)
    natives.SCREEN_FADE_IN_TAGGED(fadeTag, duration, 21)
end

function loadSpawns(spawnString)
    local data = json.decode(spawnString)

    if not data.spawns then
        error("no 'spawns' in JSON data")
    end

    for i, spawn in ipairs(data.spawns) do
        addSpawnPoint(spawn)
    end
end

local spawnNum = 1

local function checkModel(model)
    if not tonumber(model) then
        model = ramp.GetHashKey(model)
    end

    if not natives.IS_MODEL_IN_CDIMAGE(model) then
        error("invalid spawn model")
    end

    if not natives.IS_MODEL_A_PED(model) then
        error("this model ain't a ped!")
    end

    return model
end

function addSpawnPoint(spawn)
    if not tonumber(spawn.x) or not tonumber(spawn.y) or not tonumber(spawn.z) then
        error("invalid spawn position")
    end

    if not tonumber(spawn.heading) then
        error("invalid spawn heading")
    end

    if spawn.model then
        spawn.model = checkModel(spawn.model)
    end

    spawn.idx = spawnNum
    spawnNum = spawnNum + 1

    table.insert(spawnPoints, spawn)

    return spawn.idx
end

function removeSpawnPoint(spawn)
    for i = 1, #spawnPoints do
        if spawnPoints[i].idx == spawn then
            table.remove(spawnPoints, i)
            return
        end
    end
end

function setAutoSpawn(enabled)
    autoSpawnEnabled = enabled
end

function setAutoSpawnCallback(cb)
    autoSpawnCallback = cb
    autoSpawnEnabled = true
end

local function freezePlayer(id, freeze)
    local ped = ramp.GetPlayerPed(id)

    if not freeze then
        if not natives.IS_ENTITY_VISIBLE(ped) then
            natives.SET_ENTITY_VISIBLE(ped, true)
        end

        if not natives.IS_PED_IN_ANY_VEHICLE(ped, false, false, false) then
            natives.SET_ENTITY_COLLISION(ped, true, true, false)
        end

        natives.FREEZE_ENTITY_POSITION(ped, false)
        natives.SET_ENTITY_INVINCIBLE(ped, false)
    else
        if natives.IS_ENTITY_VISIBLE(ped) then
            natives.SET_ENTITY_VISIBLE(ped, false)
        end

        natives.SET_ENTITY_COLLISION(ped, false, false, false)
        natives.FREEZE_ENTITY_POSITION(ped, true)
        natives.SET_ENTITY_INVINCIBLE(ped, true)

        if not natives.IS_PED_FATALLY_INJURED(ped) then
            natives.CLEAR_PED_TASKS_IMMEDIATELY(ped, false, false)
        end
    end
end

local spawnLock = false
local spawning = false
local faded = false
local currentSpawn = 0

local function waitFor(done, limit)
    local time = ramp.GetGameTimer()

    while not done() and (ramp.GetGameTimer() - time) < limit do
        ramp.Wait(0)
    end
end

local function release()
    if faded then
        faded = false
        fadeIn(500)
    end

    freezePlayer(ramp.PlayerId(), false)
    spawning = false
    spawnLock = false
end

function spawnPlayer(spawnIdx, cb)
    if spawnLock then return end

    if not spawnIdx then
        spawnIdx = math.random(1, math.max(#spawnPoints, 1))
    end

    local spawn

    if type(spawnIdx) == 'table' then
        spawn = spawnIdx

        spawn.x = spawn.x + 0.00
        spawn.y = spawn.y + 0.00
        spawn.z = spawn.z + 0.00

        spawn.heading = spawn.heading and (spawn.heading + 0.00) or 0

        if spawn.model then
            spawn.model = checkModel(spawn.model)
        end
    else
        spawn = spawnPoints[spawnIdx]
    end

    if not spawn then
        print("tried to spawn at an invalid spawn index")

        return
    end

    spawnLock = true
    spawning = true
    currentSpawn = currentSpawn + 1

    local thisSpawn = currentSpawn

    ramp.CreateThread(function()
        if not spawn.skipFade then
            faded = true
            fadeOut(500)

            waitFor(natives.IS_SCREEN_FADED_OUT, 3000)

            if thisSpawn ~= currentSpawn then return end
        end

        freezePlayer(ramp.PlayerId(), true)

        if spawn.model then
            waitFor(function()
                natives.REQUEST_MODEL(spawn.model, false)

                return natives.HAS_MODEL_LOADED(spawn.model)
            end, 10000)

            if thisSpawn ~= currentSpawn then return end

            if natives.HAS_MODEL_LOADED(spawn.model) then
                natives.SET_PLAYER_MODEL(ramp.PlayerId(), spawn.model, false)
            else
                print("the spawn model did not load, the player keeps its own")
            end

            natives.SET_MODEL_AS_NO_LONGER_NEEDED(spawn.model)
        end

        local at = vector3(spawn.x, spawn.y, spawn.z)

        natives.REQUEST_COLLISION_AT_COORD(at)

        local ped = ramp.PlayerPedId()

        natives.SET_ENTITY_COORDS_NO_OFFSET(ped, at, false, false, false, -1.0)

        natives.NETWORK_RESURRECT_LOCAL_PLAYER(at, math.rad(spawn.heading), 0, false, nil, false)

        ped = ramp.PlayerPedId()

        natives.CLEAR_PED_TASKS_IMMEDIATELY(ped, false, false)

        waitFor(function() return natives.HAS_COLLISION_LOADED_AROUND_ENTITY(ped) end, 5000)

        if thisSpawn ~= currentSpawn then return end

        natives.SHUTDOWN_LOADING_SCREEN()

        if faded then
            faded = false
            fadeIn(500)

            waitFor(natives.IS_SCREEN_FADED_IN, 3000)

            if thisSpawn ~= currentSpawn then return end
        end

        release()

        ramp.TriggerEvent('playerSpawned', spawn)

        if cb then
            cb(spawn)
        end
    end)
end

ramp.AddEventHandler('onResourceStop', function(res)
    if res == ramp.GetCurrentResourceName() and spawning then
        currentSpawn = currentSpawn + 1
        release()
    end
end)

local respawnForced
local diedAt

ramp.CreateThread(function()
    while true do
        ramp.Wait(50)

        local playerPed = ramp.PlayerPedId()

        if playerPed then
            if autoSpawnEnabled then
                if ramp.NetworkIsPlayerActive(ramp.PlayerId()) then
                    if (diedAt and (math.abs(ramp.GetGameTimer() - diedAt) > 2000)) or respawnForced then
                        if autoSpawnCallback then
                            autoSpawnCallback()
                        else
                            spawnPlayer()
                        end

                        respawnForced = false
                    end
                end
            end

            if natives.IS_ENTITY_DEAD(playerPed) then
                if not diedAt then
                    diedAt = ramp.GetGameTimer()
                end
            else
                diedAt = nil
            end
        end
    end
end)

function forceRespawn()
    spawnLock = false
    respawnForced = true
end

exports('spawnPlayer', spawnPlayer)
exports('addSpawnPoint', addSpawnPoint)
exports('removeSpawnPoint', removeSpawnPoint)
exports('loadSpawns', loadSpawns)
exports('setAutoSpawn', setAutoSpawn)
exports('setAutoSpawnCallback', setAutoSpawnCallback)
exports('forceRespawn', forceRespawn)

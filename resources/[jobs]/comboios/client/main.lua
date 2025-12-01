local onDuty = false
local activeTrip = nil
local currentTrain = nil
local stopBlip = nil
local servicing = false
local clientConfig = nil

local function clearBlip()
    if stopBlip then
        RemoveBlip(stopBlip)
        stopBlip = nil
    end
end

local function clearTrain()
    if currentTrain and DoesEntityExist(currentTrain) then
        SetEntityAsMissionEntity(currentTrain, true, true)
        DeleteEntity(currentTrain)
    end
    currentTrain = nil
end

local function finishTrip()
    activeTrip = nil
    servicing = false
    clearBlip()
    clearTrain()
end

local function loadModel(model)
    local hash = GetHashKey(model)
    if not IsModelInCdimage(hash) then return false end

    RequestModel(hash)
    local timeout = 0
    while not HasModelLoaded(hash) and timeout < 5000 do
        Wait(50)
        timeout = timeout + 50
    end

    return HasModelLoaded(hash)
end

local function spawnTrain(line)
    clearTrain()

    if not loadModel(line.model or 'freight') then
        TriggerEvent('rp_core:notify', _U('comboios_train_failed'), 'error')
        return nil
    end

    local spawn = line.spawn or line.stops[1] and line.stops[1].coords
    if not spawn then
        TriggerEvent('rp_core:notify', 'Sem coordenadas para spawn do comboio.', 'error')
        return nil
    end

    local train
    if line.missionType then
        train = CreateMissionTrain(line.missionType, spawn.x, spawn.y, spawn.z, true)
    else
        train = CreateVehicle(GetHashKey(line.model or 'freight'), spawn.x, spawn.y, spawn.z, spawn.w or 0.0, true, false)
    end

    if not train or not DoesEntityExist(train) then
        TriggerEvent('rp_core:notify', _U('comboios_train_failed'), 'error')
        return nil
    end

    SetEntityHeading(train, spawn.w or 0.0)
    SetTrainCruiseSpeed(train, line.cruiseSpeed or (clientConfig and clientConfig.defaultCruiseSpeed) or 13.0)
    SetVehicleEngineOn(train, true, true, false)
    SetEntityAsMissionEntity(train, true, true)

    return train
end

local function addStopBlip(coords, label)
    clearBlip()
    stopBlip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(stopBlip, 795)
    SetBlipColour(stopBlip, 46)
    SetBlipScale(stopBlip, 0.85)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(label or 'Paragem')
    EndTextCommandSetBlipName(stopBlip)
end

local function startTrip(lineId, line)
    activeTrip = {
        id = lineId,
        line = line,
        index = 1
    }

    currentTrain = spawnTrain(line)
    if not currentTrain then
        activeTrip = nil
        return
    end

    local firstStop = line.stops and line.stops[1]
    if firstStop then
        addStopBlip(firstStop.coords, firstStop.label)
        TriggerEvent('rp_core:notify', _U('comboios_stop_prompt', firstStop.label or line.label, math.floor(#(firstStop.coords - GetEntityCoords(currentTrain)))), 'info')
    end
end

local function handleStop()
    if not activeTrip or not currentTrain or servicing then return end

    local stop = activeTrip.line.stops[activeTrip.index]
    if not stop then return end

    local trainCoords = GetEntityCoords(currentTrain)
    local distance = #(trainCoords - stop.coords)
    if distance > 25.0 then return end

    local speedKmh = GetEntitySpeed(currentTrain) * 3.6
    local label = stop.label or string.format('Paragem %s', activeTrip.index)

    DrawMarker(1, stop.coords.x, stop.coords.y, stop.coords.z + 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2.4, 2.4, 2.4, 30, 180, 60, 180, false, true, 2, false, nil, nil, false)
    BeginTextCommandDisplayHelp('STRING')
    AddTextComponentSubstringPlayerName(string.format('Abranda o comboio e pressiona ~INPUT_CONTEXT~ para atender %s. Velocidade atual: %.1f km/h', label, speedKmh))
    EndTextCommandDisplayHelp(0, false, true, -1)

    if distance < 8.0 and speedKmh < 6.0 and IsControlJustReleased(0, 38) then
        servicing = true
        SetTrainCruiseSpeed(currentTrain, 0.0)
        FreezeEntityPosition(currentTrain, true)
        TriggerEvent('rp_core:notify', _U('comboios_stop_servicing', label), 'info')

        local dwell = (stop.dwellSeconds or (clientConfig and clientConfig.defaultDwellSeconds) or 10) * 1000
        CreateThread(function()
            Wait(dwell)
            FreezeEntityPosition(currentTrain, false)
            SetTrainCruiseSpeed(currentTrain, activeTrip.line.cruiseSpeed or (clientConfig and clientConfig.defaultCruiseSpeed) or 13.0)
            servicing = false
            TriggerServerEvent('comboios:stopServiced', activeTrip.index)
        end)
    end
end

local function handleTrip()
    if not activeTrip or not currentTrain then
        return
    end

    local stop = activeTrip.line.stops and activeTrip.line.stops[activeTrip.index]
    if not stop then return end

    local trainCoords = GetEntityCoords(currentTrain)
    local distance = #(trainCoords - stop.coords)

    if distance < 150.0 then
        addStopBlip(stop.coords, stop.label)
        handleStop()
    else
        if stopBlip then
            BeginTextCommandDisplayHelp('STRING')
            AddTextComponentSubstringPlayerName(string.format('Segue para %s (%.0fm)', stop.label or 'próxima paragem', distance))
            EndTextCommandDisplayHelp(0, false, true, -1)
        end
    end
end

RegisterNetEvent('comboios:setDuty', function(state, cfg)
    onDuty = state
    clientConfig = cfg
    finishTrip()

    if onDuty then
        TriggerEvent('rp_core:notify', _U('comboios_duty_on'), 'success')
    else
        TriggerEvent('rp_core:notify', _U('comboios_duty_off'), 'info')
    end
end)

RegisterNetEvent('comboios:startTrip', function(lineId, line, cfg)
    clientConfig = cfg
    finishTrip()
    startTrip(lineId, line)

    if line and line.label then
        TriggerEvent('rp_core:notify', _U('comboios_train_prepared', line.label), 'success')
    end
end)

RegisterNetEvent('comboios:nextStop', function(index, stop)
    if not activeTrip then return end
    activeTrip.index = index
    addStopBlip(stop.coords, stop.label)
    TriggerEvent('rp_core:notify', _U('comboios_next_stop', stop.label or index), 'info')
end)

RegisterNetEvent('comboios:finishTrip', function()
    finishTrip()
end)

CreateThread(function()
    while true do
        Wait(0)

        if onDuty and activeTrip then
            handleTrip()
        else
            Wait(400)
        end
    end
end)

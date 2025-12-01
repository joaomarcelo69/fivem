local onDuty = false
local config = LogisticaConfig
local currentDelivery = nil
local currentStage = nil
local stageBlip = nil
local dutyVehicle = 0
local isInteracting = false

local function removeBlip()
    if stageBlip and DoesBlipExist(stageBlip) then
        RemoveBlip(stageBlip)
    end
    stageBlip = nil
end

local function spawnVehicle()
    if not config or not config.depot or not config.depot.vehicle then return end

    local vehicleInfo = config.depot.vehicle
    local model = GetHashKey(vehicleInfo.model or 'mule3')

    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(0)
    end

    local spawn = vehicleInfo.spawn or vector4(0.0, 0.0, 0.0, 0.0)
    local vehicle = CreateVehicle(model, spawn.x, spawn.y, spawn.z, spawn.w or 0.0, true, false)
    SetVehicleOnGroundProperly(vehicle)
    SetVehicleDirtLevel(vehicle, 0.0)
    SetVehicleNumberPlateText(vehicle, (vehicleInfo.platePrefix or 'LOG') .. math.random(100, 999))
    TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
    SetModelAsNoLongerNeeded(model)

    dutyVehicle = vehicle
end

local function deleteVehicle()
    if dutyVehicle ~= 0 and DoesEntityExist(dutyVehicle) then
        DeleteVehicle(dutyVehicle)
    end
    dutyVehicle = 0
end

local function setStageBlip(coords, label)
    removeBlip()
    if not coords then return end

    stageBlip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(stageBlip, 477)
    SetBlipScale(stageBlip, 0.85)
    SetBlipColour(stageBlip, 38)
    SetBlipAsShortRange(stageBlip, false)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(label or 'Entrega Logística')
    EndTextCommandSetBlipName(stageBlip)

    SetNewWaypoint(coords.x, coords.y)
end

local function handlePrompt(coords, text)
    DrawMarker(1, coords.x, coords.y, coords.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.5, 1.5, 1.0, 30, 144, 255, 120, false, false, 2, false, nil, nil, false)

    local distance = #(GetEntityCoords(PlayerPedId()) - coords)
    if distance < 1.5 and not isInteracting then
        BeginTextCommandDisplayHelp('STRING')
        AddTextComponentSubstringPlayerName(text)
        EndTextCommandDisplayHelp(0, false, true, 0)

        if IsControlJustPressed(0, 38) then
            return true
        end
    end

    return false
end

RegisterNetEvent('logistica:setDuty', function(state, newConfig)
    onDuty = state
    if newConfig then
        config = newConfig
    end

    if onDuty then
        spawnVehicle()
    else
        deleteVehicle()
        removeBlip()
        currentDelivery = nil
        currentStage = nil
        isInteracting = false
    end
end)

RegisterNetEvent('logistica:startDelivery', function(routeId, route, manifest, crates, payout, newConfig)
    currentDelivery = {
        id = routeId,
        route = route,
        manifest = manifest,
        crates = crates,
        payout = payout
    }
    currentStage = 'pickup'
    if newConfig then
        config = newConfig
    end

    if config and config.depot then
        setStageBlip(config.depot.pickup, 'Carregamento de Mercadorias')
    end
end)

RegisterNetEvent('logistica:setStage', function(stage, route, newConfig)
    currentStage = stage
    if newConfig then
        config = newConfig
    end

    if stage == 'delivery' and route then
        setStageBlip(route.location, route.label)
    elseif stage == 'return' and config and config.depot then
        setStageBlip(config.depot.dropoff, 'Entrega de Manifesto')
    end
end)

RegisterNetEvent('logistica:complete', function()
    currentDelivery = nil
    currentStage = nil
    removeBlip()
end)

Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        if onDuty and currentStage then
            sleep = 0
            if currentStage == 'pickup' and config and config.depot then
                local coords = config.depot.pickup
                if handlePrompt(coords, '~INPUT_CONTEXT~ Carregar mercadorias') then
                    isInteracting = true
                    TaskStartScenarioInPlace(PlayerPedId(), 'WORLD_HUMAN_CLIPBOARD', 0, true)
                    Wait(config.loadingTime or 6000)
                    ClearPedTasks(PlayerPedId())
                    TriggerServerEvent('logistica:loaded')
                    isInteracting = false
                end
            elseif currentStage == 'delivery' and currentDelivery and currentDelivery.route then
                local coords = currentDelivery.route.location
                if handlePrompt(coords, '~INPUT_CONTEXT~ Descarregar mercadoria') then
                    isInteracting = true
                    TaskStartScenarioInPlace(PlayerPedId(), 'PROP_HUMAN_BUM_BIN', 0, true)
                    Wait(config.unloadingTime or 6500)
                    ClearPedTasks(PlayerPedId())
                    TriggerServerEvent('logistica:delivered')
                    isInteracting = false
                end
            elseif currentStage == 'return' and config and config.depot then
                local coords = config.depot.dropoff
                if handlePrompt(coords, '~INPUT_CONTEXT~ Fechar manifesto') then
                    isInteracting = true
                    TaskStartScenarioInPlace(PlayerPedId(), 'WORLD_HUMAN_CLIPBOARD', 0, true)
                    Wait(3500)
                    ClearPedTasks(PlayerPedId())
                    TriggerServerEvent('logistica:finalize')
                    isInteracting = false
                end
            end
        end
        Wait(sleep)
    end
end)

AddEventHandler('onClientResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    deleteVehicle()
    removeBlip()
end)

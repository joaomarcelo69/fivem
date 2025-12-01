local onDuty = false
local config = LimpezaConfig
local currentRoute = nil
local currentIndex = 0
local currentBlip = nil
local dutyVehicle = 0
local assignedVehicle = nil
local isCollecting = false
local awaitingReturn = false
local returnCoords = nil

local function removeBlip()
    if currentBlip and DoesBlipExist(currentBlip) then
        RemoveBlip(currentBlip)
    end
    currentBlip = nil
end

local function applyVehicleAppearance(vehicle, info)
    if not info then return end

    if info.colours then
        local primary = info.colours.primary
        local secondary = info.colours.secondary
        if primary and secondary then
            SetVehicleColours(vehicle, primary, secondary)
        end
        if info.colours.pearlescent or info.colours.wheel then
            local currentPearl, currentWheel = GetVehicleExtraColours(vehicle)
            SetVehicleExtraColours(
                vehicle,
                info.colours.pearlescent or currentPearl,
                info.colours.wheel or currentWheel
            )
        end
    end

    if info.livery then
        SetVehicleLivery(vehicle, info.livery)
    end

    if info.extras then
        for extraId, enabled in pairs(info.extras) do
            local idx = tonumber(extraId)
            if idx then
                SetVehicleExtra(vehicle, idx, enabled and 0 or 1)
            end
        end
    end
end

local function spawnVehicle()
    if not config or not config.depot then return end

    local info = assignedVehicle or config.depot.vehicle
    if not info then return end

    local model = GetHashKey(info.model or 'trash2')
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(0)
    end

    local spawn = info.spawn or (config.depot.vehicle and config.depot.vehicle.spawn) or vector4(0.0, 0.0, 0.0, 0.0)
    local vehicle = CreateVehicle(model, spawn.x, spawn.y, spawn.z, spawn.w or 0.0, true, false)
    SetVehicleOnGroundProperly(vehicle)
    SetVehicleDirtLevel(vehicle, 0.0)
    SetVehicleNumberPlateText(vehicle, (info.platePrefix or 'LIMP') .. math.random(100, 999))
    TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
    applyVehicleAppearance(vehicle, info)
    SetModelAsNoLongerNeeded(model)

    dutyVehicle = vehicle
end

local function deleteVehicle()
    if dutyVehicle ~= 0 and DoesEntityExist(dutyVehicle) then
        DeleteVehicle(dutyVehicle)
    end
    dutyVehicle = 0
end

local function setBlip(coords, label)
    removeBlip()
    if not coords then return end

    currentBlip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(currentBlip, 318)
    SetBlipColour(currentBlip, 25)
    SetBlipScale(currentBlip, 0.8)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(label or 'Contentor Urbano')
    EndTextCommandSetBlipName(currentBlip)
    SetNewWaypoint(coords.x, coords.y)
end

local function drawCollectMarker(coords)
    DrawMarker(20, coords.x, coords.y, coords.z + 0.15, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.8, 0.8, 0.8, 90, 230, 90, 120, false, true, 2, false, nil, nil, false)
end

RegisterNetEvent('limpeza:setDuty', function(state, newConfig, vehicleInfo)
    onDuty = state
    if newConfig then
        config = newConfig
    end

    if vehicleInfo then
        assignedVehicle = vehicleInfo
    elseif not assignedVehicle then
        assignedVehicle = config and config.depot and config.depot.vehicle or nil
    end

    if onDuty then
        spawnVehicle()
    else
        deleteVehicle()
        removeBlip()
        currentRoute = nil
        currentIndex = 0
        awaitingReturn = false
        returnCoords = nil
    end
end)

RegisterNetEvent('limpeza:setVehicle', function(vehicleInfo, shouldRespawn)
    assignedVehicle = vehicleInfo or assignedVehicle

    if shouldRespawn and onDuty then
        deleteVehicle()
        spawnVehicle()
    end
end)

RegisterNetEvent('limpeza:startRoute', function(routeId, route, newConfig)
    if newConfig then
        config = newConfig
    end

    currentRoute = route
    currentIndex = 1
    awaitingReturn = false
    returnCoords = nil

    if route and route.bins then
        setBlip(route.bins[1], route.label)
    end
end)

RegisterNetEvent('limpeza:advanceRoute', function(index, coords)
    currentIndex = index
    setBlip(coords, currentRoute and currentRoute.label)
end)

RegisterNetEvent('limpeza:routeFinished', function(returnPoint)
    currentIndex = 0
    awaitingReturn = true
    returnCoords = returnPoint
    setBlip(returnPoint, 'Regresso à Estação')
end)

RegisterNetEvent('limpeza:reset', function()
    currentRoute = nil
    currentIndex = 0
    awaitingReturn = false
    returnCoords = nil
    removeBlip()
end)

Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        if onDuty and currentRoute and currentRoute.bins and currentIndex > 0 then
            sleep = 0
            local coords = currentRoute.bins[currentIndex]
            if coords then
                drawCollectMarker(coords)
                local distance = #(GetEntityCoords(PlayerPedId()) - coords)
                if distance < 1.5 and not isCollecting then
                    BeginTextCommandDisplayHelp('STRING')
                    AddTextComponentSubstringPlayerName(_U('limpeza_collect_prompt'))
                    EndTextCommandDisplayHelp(0, false, true, 0)

                    if IsControlJustPressed(0, 38) then
                        isCollecting = true
                        TaskStartScenarioInPlace(PlayerPedId(), 'WORLD_HUMAN_GARDENER_LEAF_BLOWER', 0, true)
                        Wait(config.pickupTime or 4000)
                        ClearPedTasks(PlayerPedId())
                        TriggerServerEvent('limpeza:binCollected')
                        isCollecting = false
                    end
                end
            end
        elseif onDuty and awaitingReturn and returnCoords then
            sleep = 0
            local coords = returnCoords
            DrawMarker(1, coords.x, coords.y, coords.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.5, 1.5, 1.0, 80, 180, 250, 100, false, false, 2, false, nil, nil, false)
            if #(GetEntityCoords(PlayerPedId()) - coords) < 2.0 then
                BeginTextCommandDisplayHelp('STRING')
                AddTextComponentSubstringPlayerName('Use ~INPUT_CONTEXT~ para terminar o turno.')
                EndTextCommandDisplayHelp(0, false, true, 0)
                if IsControlJustPressed(0, 38) then
                    TriggerServerEvent('limpeza:finalizar')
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

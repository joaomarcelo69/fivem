local hubs = {}

local function drawHelp(coords, text)
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry('STRING')
    SetTextCentre(true)
    AddTextComponentString(text)
    SetDrawOrigin(coords.x, coords.y, coords.z + 0.98, 0)
    DrawText(0.0, 0.0)
    ClearDrawOrigin()
end

local function loadModel(model)
    local hash = type(model) == 'number' and model or GetHashKey(model)
    if not IsModelValid(hash) then return false end

    if not HasModelLoaded(hash) then
        RequestModel(hash)
        while not HasModelLoaded(hash) do
            Wait(10)
        end
    end

    return hash
end

RegisterNetEvent('job_hubs:setConfig', function(data)
    hubs = data or {}
end)

RegisterNetEvent('job_hubs:spawnVehicle', function(vehicleCfg, fallbackSpawn)
    if not vehicleCfg then return end
    local spawn = vehicleCfg.spawn or fallbackSpawn
    if not spawn then return end

    local hash = loadModel(vehicleCfg.model)
    if not hash then
        TriggerEvent('rp_core:notify', ('Modelo de viatura inválido: %s'):format(vehicleCfg.model), 'error')
        return
    end

    local veh = CreateVehicle(hash, spawn.x, spawn.y, spawn.z, spawn.w or 0.0, true, false)
    SetVehicleOnGroundProperly(veh)

    if vehicleCfg.colours then
        SetVehicleColours(veh, vehicleCfg.colours.primary or 0, vehicleCfg.colours.secondary or 0)
    end

    if vehicleCfg.livery then
        SetVehicleLivery(veh, vehicleCfg.livery)
    end

    if vehicleCfg.extras then
        for extraId, enabled in pairs(vehicleCfg.extras) do
            SetVehicleExtra(veh, extraId, not enabled)
        end
    end

    if vehicleCfg.platePrefix then
        SetVehicleNumberPlateText(veh, (vehicleCfg.platePrefix .. math.random(100, 999)):sub(1, 8))
    end

    SetPedIntoVehicle(PlayerPedId(), veh, -1)
    TriggerEvent('rp_core:notify', ('Viatura "%s" pronta para serviço.'):format(vehicleCfg.label or vehicleCfg.id or vehicleCfg.model), 'success')
end)

CreateThread(function()
    TriggerServerEvent('job_hubs:requestConfig')

    while true do
        Wait(0)
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local hasDrawn = false

        for job, hub in pairs(hubs) do
            if hub.duty then
                local dist = #(coords - hub.duty)
                if dist <= 5.0 then
                    drawHelp(hub.duty, ('[%s] Cacifo/briefing (%s) | /jobkit'):format(job, hub.label or 'Posto'))
                    hasDrawn = true
                end
            end

            if hub.garage then
                local dist = #(coords - hub.garage)
                if dist <= 7.5 then
                    drawHelp(hub.garage, ('[%s] Garagem de serviço | /jobviatura [id]'):format(job))
                    hasDrawn = true
                end
            end
        end

        if not hasDrawn then
            Wait(500)
        end
    end
end)

local onDuty = false
local config = BombeirosConfig
local dutyVehicles = {}
local incidentBlip = nil
local incidentFire = 0
local incidentCoords = nil

local function cleanupVehicles()
    for _, veh in ipairs(dutyVehicles) do
        if DoesEntityExist(veh) then
            DeleteVehicle(veh)
        end
    end
    dutyVehicles = {}
end

local function applyVehicleAppearance(vehicle, entry)
    if not entry then return end

    if entry.colours then
        local primary = entry.colours.primary
        local secondary = entry.colours.secondary
        if primary and secondary then
            SetVehicleColours(vehicle, primary, secondary)
        end
    end

    if entry.livery then
        SetVehicleLivery(vehicle, entry.livery)
    end

    if entry.extras then
        for extraId, enabled in pairs(entry.extras) do
            local idx = tonumber(extraId)
            if idx then
                SetVehicleExtra(vehicle, idx, enabled and 0 or 1)
            end
        end
    end
end

local function spawnVehicle(entry)
    if not entry then return end

    local model = GetHashKey(entry.model or 'firetruk')
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(0)
    end

    local spawn = entry.spawn or vector4(0.0, 0.0, 0.0, 0.0)
    local vehicle = CreateVehicle(model, spawn.x, spawn.y, spawn.z, spawn.w or 0.0, true, false)
    SetVehicleOnGroundProperly(vehicle)
    SetVehicleDirtLevel(vehicle, 0.0)
    SetVehicleNumberPlateText(vehicle, (entry.platePrefix or 'BOM') .. math.random(100, 999))
    TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
    SetModelAsNoLongerNeeded(model)

    applyVehicleAppearance(vehicle, entry)
    table.insert(dutyVehicles, vehicle)
end

local function applyUniform()
    if not config or not config.uniform then return end

    local ped = PlayerPedId()
    local model = GetEntityModel(ped)
    local gender = model == GetHashKey('mp_f_freemode_01') and 'female' or 'male'
    local uniform = config.uniform[gender]
    if not uniform then return end

    if uniform.tshirt then
        SetPedComponentVariation(ped, 8, uniform.tshirt.drawable, uniform.tshirt.texture, 2)
    end
    if uniform.torso then
        SetPedComponentVariation(ped, 11, uniform.torso.drawable, uniform.torso.texture, 2)
    end
    if uniform.legs then
        SetPedComponentVariation(ped, 4, uniform.legs.drawable, uniform.legs.texture, 2)
    end
    if uniform.shoes then
        SetPedComponentVariation(ped, 6, uniform.shoes.drawable, uniform.shoes.texture, 2)
    end
    if uniform.accessory then
        SetPedComponentVariation(ped, 7, uniform.accessory.drawable, uniform.accessory.texture, 2)
    end
    if uniform.hat then
        SetPedPropIndex(ped, 0, uniform.hat.drawable, uniform.hat.texture, true)
    end
end

local function equip()
    if not config then return end

    local ped = PlayerPedId()
    SetPedArmour(ped, config.armour or 0)

    for _, weapon in ipairs(config.equipment or {}) do
        GiveWeaponToPed(ped, GetHashKey(weapon.weapon), weapon.ammo or 0, false, true)
    end
end

local function clearIncident()
    if incidentBlip and DoesBlipExist(incidentBlip) then
        RemoveBlip(incidentBlip)
    end
    incidentBlip = nil

    if incidentFire ~= 0 then
        if incidentCoords then
            StopFireInRange(incidentCoords.x, incidentCoords.y, incidentCoords.z, (config and config.incidentRadius) or 25.0)
        end
        RemoveScriptFire(incidentFire)
    end
    incidentFire = 0
    incidentCoords = nil
end

local function startIncident(caller, payload)
    clearIncident()

    if not payload or not payload.x then return end

    incidentCoords = vector3(payload.x, payload.y, payload.z)

    incidentBlip = AddBlipForCoord(payload.x, payload.y, payload.z)
    SetBlipSprite(incidentBlip, payload.sprite or 436)
    SetBlipColour(incidentBlip, payload.colour or 1)
    SetBlipScale(incidentBlip, payload.scale or 1.1)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(payload.label or 'Ocorrência Bombeiros')
    EndTextCommandSetBlipName(incidentBlip)

    SetNewWaypoint(payload.x, payload.y)

    TriggerEvent('rp_core:notify', _U('bombeiros_call_received', caller or 'Central 112', payload.description or 'Incêndio'), 'warning')

    incidentFire = StartScriptFire(payload.x, payload.y, payload.z, payload.radius or (config and config.incidentRadius) or 25, true)
end

RegisterNetEvent('bombeiros:setDuty', function(state, newConfig)
    onDuty = state
    if newConfig then
        config = newConfig
    end

    if onDuty then
        applyUniform()
        equip()
        cleanupVehicles()
        if config.vehicles then
            local defaultId = config.defaultVehicle or 'urbano'
            local entry = config.vehicles[defaultId]
            if not entry then
                local firstKey, firstEntry = next(config.vehicles)
                defaultId, entry = firstKey, firstEntry
            end
            if entry then
                spawnVehicle(entry)
                TriggerEvent('rp_core:notify', _U('bombeiros_vehicle_assigned', entry.label or defaultId), 'success')
            end
        end
    else
        cleanupVehicles()
        clearIncident()
        ClearPedProp(PlayerPedId(), 0)
    end
end)

RegisterNetEvent('bombeiros:dispatch', function(caller, payload, newConfig)
    if newConfig then
        config = newConfig
    end
    startIncident(caller, payload)
end)

RegisterNetEvent('bombeiros:clearIncident', function()
    clearIncident()
end)

RegisterNetEvent('bombeiros:refillVehicle', function(hydrant)
    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_WELDING', 0, true)
    Wait(5000)
    ClearPedTasks(ped)

    if hydrant then
        SetNewWaypoint(hydrant.x, hydrant.y)
    end
end)

RegisterNetEvent('bombeiros:spawnVehicle', function(vehicleId, newConfig)
    if newConfig then
        config = newConfig
    end

    if not onDuty then
        TriggerEvent('rp_core:notify', _U('bombeiros_not_on_duty'), 'error')
        return
    end

    local entry = config.vehicles and config.vehicles[vehicleId]
    if not entry then
        TriggerEvent('rp_core:notify', _U('bombeiros_vehicle_invalid', vehicleId or '?'), 'error')
        return
    end

    cleanupVehicles()
    spawnVehicle(entry)
    TriggerEvent('rp_core:notify', _U('bombeiros_vehicle_assigned', entry.label or vehicleId), 'success')
end)

AddEventHandler('onClientResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    cleanupVehicles()
    clearIncident()
end)

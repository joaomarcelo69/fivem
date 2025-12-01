local onDuty = false
local config = GNRConfig
local patrolBlip = nil
local patrolRadiusBlip = nil
local dutyVehicle = 0
local roadblockObjects = {}

local function clearRoadblock()
    for _, object in ipairs(roadblockObjects) do
        if DoesEntityExist(object) then
            DeleteObject(object)
        end
    end
    roadblockObjects = {}
end

local function deleteVehicle()
    if dutyVehicle ~= 0 and DoesEntityExist(dutyVehicle) then
        DeleteVehicle(dutyVehicle)
    end
    dutyVehicle = 0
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

local function giveEquipment()
    if not config then return end

    local ped = PlayerPedId()
    SetPedArmour(ped, config.armour or 0)

    if config.dutyWeapons then
        for _, weapon in ipairs(config.dutyWeapons) do
            GiveWeaponToPed(ped, GetHashKey(weapon.weapon), weapon.ammo or 0, false, true)
        end
    end
end

local function spawnVehicle()
    if not config or not config.vehicle then return end

    local vehicleInfo = config.vehicle
    local model = GetHashKey(vehicleInfo.model or 'riot')

    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(0)
    end

    local spawn = vehicleInfo.spawn or vector4(0.0, 0.0, 0.0, 0.0)
    local veh = CreateVehicle(model, spawn.x, spawn.y, spawn.z, spawn.w or 0.0, true, false)
    SetVehicleOnGroundProperly(veh)
    SetVehicleDirtLevel(veh, 0.0)
    SetVehicleNumberPlateText(veh, (vehicleInfo.platePrefix or 'GNR') .. math.random(100, 999))
    SetVehicleModKit(veh, 0)
    SetVehicleMod(veh, 11, 2, false)
    SetVehicleHasBeenOwnedByPlayer(veh, true)

    TaskWarpPedIntoVehicle(PlayerPedId(), veh, -1)
    SetModelAsNoLongerNeeded(model)

    dutyVehicle = veh
end

local function clearPatrolBlip()
    if patrolBlip and DoesBlipExist(patrolBlip) then
        RemoveBlip(patrolBlip)
    end
    patrolBlip = nil

    if patrolRadiusBlip and DoesBlipExist(patrolRadiusBlip) then
        RemoveBlip(patrolRadiusBlip)
    end
    patrolRadiusBlip = nil
end

RegisterNetEvent('gnr:setDuty', function(state, newConfig)
    onDuty = state
    if newConfig then
        config = newConfig
    end

    if onDuty then
        applyUniform()
        giveEquipment()
        spawnVehicle()
    else
        clearPatrolBlip()
        deleteVehicle()
        clearRoadblock()
        ClearPedProp(PlayerPedId(), 0)
    end
end)

RegisterNetEvent('gnr:setPatrol', function(zoneId, zone)
    if patrolRadiusBlip and DoesBlipExist(patrolRadiusBlip) then
        RemoveBlip(patrolRadiusBlip)
    end
    if patrolBlip and DoesBlipExist(patrolBlip) then
        RemoveBlip(patrolBlip)
    end

    if not zone then return end

    patrolBlip = AddBlipForCoord(zone.coords.x, zone.coords.y, zone.coords.z)
    SetBlipSprite(patrolBlip, 60)
    SetBlipScale(patrolBlip, 0.85)
    SetBlipColour(patrolBlip, 25)
    SetBlipAsShortRange(patrolBlip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(zone.label or 'Patrulha GNR')
    EndTextCommandSetBlipName(patrolBlip)

    patrolRadiusBlip = AddBlipForRadius(zone.coords.x, zone.coords.y, zone.coords.z, zone.radius or 250.0)
    SetBlipAlpha(patrolRadiusBlip, 120)
    SetBlipColour(patrolRadiusBlip, 52)
    SetBlipDisplay(patrolRadiusBlip, 3)

    SetNewWaypoint(zone.coords.x, zone.coords.y)
end)

RegisterNetEvent('gnr:createRoadblock', function(props)
    clearRoadblock()

    if not props or #props == 0 then return end

    local ped = PlayerPedId()
    local origin = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    local forward = GetEntityForwardVector(ped)

    for index, prop in ipairs(props) do
        local model = GetHashKey(prop)
        RequestModel(model)
        local timeout = 0
        while not HasModelLoaded(model) and timeout < 500 do
            timeout = timeout + 1
            Wait(0)
        end

        local offset = vector3(
            origin.x + forward.x * (index + 1.5),
            origin.y + forward.y * (index + 1.5),
            origin.z
        )

        local object = CreateObject(model, offset.x, offset.y, offset.z - 1.0, true, true, false)
        SetEntityHeading(object, heading)
        PlaceObjectOnGroundProperly(object)
        FreezeEntityPosition(object, true)
        SetModelAsNoLongerNeeded(model)
        table.insert(roadblockObjects, object)
    end
end)

RegisterNetEvent('gnr:receiveBackup', function(officer, message)
    TriggerEvent('rp_core:notify', _U('gnr_backup_alert', officer, message), 'warning')
end)

AddEventHandler('onClientResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    clearPatrolBlip()
    deleteVehicle()
    clearRoadblock()
end)

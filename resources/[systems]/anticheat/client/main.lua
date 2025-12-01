local config = {
    enabled = true,
    godmodeHealth = 200,
    speedThreshold = 16.0,
    weaponBlacklist = {},
    reportCooldown = 30,
    teleportDistance = 140.0,
    teleportGrace = 6,
    detectInvisible = true,
    noclipSpeed = 13.5,
    noclipHeight = 4.0,
    vehicleAcceleration = {
        enabled = false,
        maxDelta = 22.5
    }
}

local recentFlags = {}
local lastCoords = nil
local lastCoordTime = 0
local invisibleTicks = 0
local lastVehicleSpeed = 0.0

local function vectorDistance(a, b)
    if not a or not b then
        return 0.0
    end

    local dx = a.x - b.x
    local dy = a.y - b.y
    local dz = a.z - b.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function applyConfig(data)
    if type(data) ~= 'table' then
        return
    end

    for key, value in pairs(data) do
        config[key] = value
    end

end

local function shouldReport(reason)
    local now = GetGameTimer()
    local delay = (config.reportCooldown or 30) * 1000
    local last = recentFlags[reason]
    if last and (now - last) < delay then
        return false
    end

    recentFlags[reason] = now
    return true
end

local function flag(reason, detail)
    if not config.enabled then
        return
    end

    if not shouldReport(reason) then
        return
    end

    TriggerServerEvent('rp_anticheat:flag', reason, detail)
end

RegisterNetEvent('rp_anticheat:config', function(serverConfig)
    applyConfig(serverConfig)
end)

AddEventHandler('onClientResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    TriggerServerEvent('rp_anticheat:requestConfig')
end)

AddEventHandler('playerSpawned', function()
    lastCoords = nil
    lastCoordTime = GetGameTimer()
end)

CreateThread(function()
    while true do
        Wait(4000)

        if not config.enabled then
            goto continue
        end

        local ped = PlayerPedId()
        if DoesEntityExist(ped) then
            local health = GetEntityHealth(ped)
            local invincible = GetPlayerInvincible(PlayerId())
            if health > (config.godmodeHealth or 200) or invincible then
                flag('godmode', ('vida=%d invencivel=%s'):format(health, tostring(invincible)))
            end
        end

        ::continue::
    end
end)

CreateThread(function()
    while true do
        Wait(600)

        if not config.enabled then
            goto continue
        end

        local ped = PlayerPedId()
        if not DoesEntityExist(ped) then
            goto continue
        end

        local speed = GetEntitySpeed(ped)
        local threshold = config.speedThreshold or 16.0
        if speed > threshold then
            local inVehicle = IsPedInAnyVehicle(ped, false)
            local allowed = true

            if inVehicle then
                local vehicle = GetVehiclePedIsIn(ped, false)
                allowed = GetPedInVehicleSeat(vehicle, -1) == ped
            end

            if allowed then
                flag('speed', ('velocidade=%.2f'):format(speed))
            end
        end

        ::continue::
    end
end)

CreateThread(function()
    while true do
        Wait(1500)

        if not config.enabled then
            goto continue
        end

        if not config.weaponBlacklist or #config.weaponBlacklist == 0 then
            goto continue
        end

        local ped = PlayerPedId()
        if not DoesEntityExist(ped) then
            goto continue
        end

        local weapon = GetSelectedPedWeapon(ped)
        for _, name in ipairs(config.weaponBlacklist) do
            local hash = type(name) == 'number' and name or GetHashKey(name)
            if weapon == hash then
                flag('weapon', tostring(name))
                RemoveWeaponFromPed(ped, weapon)
                break
            end
        end

        ::continue::
    end
end)

CreateThread(function()
    while true do
        Wait(1200)

        if not config.enabled then
            goto continue
        end

        local ped = PlayerPedId()
        if not DoesEntityExist(ped) then
            goto continue
        end

        local coords = GetEntityCoords(ped)
        local now = GetGameTimer()
        if not lastCoords then
            lastCoords = coords
            lastCoordTime = now
            goto continue
        end

        local distance = vectorDistance(coords, lastCoords)
        local threshold = config.teleportDistance or 140.0
        local grace = (config.teleportGrace or 6) * 1000
        if distance > threshold then
            local delta = now - (lastCoordTime or now)
            local inVehicle = IsPedInAnyVehicle(ped, false)
            if delta < grace and not inVehicle and not IsPedFalling(ped) and not IsPedRagdoll(ped) then
                flag('teleport', ('distancia=%.2f tempo=%d'):format(distance, delta))
            end
        end

        lastCoords = coords
        lastCoordTime = now

        if config.detectInvisible then
            if not IsEntityVisible(ped) then
                invisibleTicks = invisibleTicks + 1
                if invisibleTicks >= 5 then
                    flag('invisibilidade', ('ticks=%d'):format(invisibleTicks))
                    invisibleTicks = 0
                end
            else
                invisibleTicks = 0
            end
        end

        if config.noclipSpeed and config.noclipSpeed > 0 then
            if not IsPedInAnyVehicle(ped, false) and IsPedOnFoot(ped) then
                local speed = GetEntitySpeed(ped)
                local height = GetEntityHeightAboveGround(ped)
                if speed > config.noclipSpeed and height > (config.noclipHeight or 4.0) and not IsPedJumping(ped) then
                    flag('noclip', ('velocidade=%.2f altura=%.2f'):format(speed, height))
                end
            end
        end

        ::continue::
    end
end)

CreateThread(function()
    while true do
        Wait(700)

        if not config.enabled then
            goto continue
        end

        local ped = PlayerPedId()
        if not DoesEntityExist(ped) then
            goto continue
        end

        local vehicleConfig = config.vehicleAcceleration or {}
        if not vehicleConfig.enabled then
            lastVehicleSpeed = 0.0
            goto continue
        end

        if IsPedInAnyVehicle(ped, false) then
            local vehicle = GetVehiclePedIsIn(ped, false)
            if GetPedInVehicleSeat(vehicle, -1) == ped then
                local speed = GetEntitySpeed(vehicle)
                local delta = speed - (lastVehicleSpeed or 0.0)
                if delta > (vehicleConfig.maxDelta or 22.5) and speed > 10.0 then
                    flag('aceleracao', ('delta=%.2f velocidade=%.2f'):format(delta, speed))
                end
                lastVehicleSpeed = speed
            else
                lastVehicleSpeed = 0.0
            end
        else
            lastVehicleSpeed = 0.0
        end

        ::continue::
    end
end)

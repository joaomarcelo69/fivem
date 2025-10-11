local QBCore = exports['qb-core']:GetCoreObject()

-- Verificações de velocidade
if Config.SpeedHack then
    CreateThread(function()
        while true do
            local ped = PlayerPedId()
            local speed = GetEntitySpeed(ped) * 3.6 -- converter para km/h
            
            if not IsPedInAnyVehicle(ped, false) and speed > Config.MaxSpeed then
                TriggerServerEvent('pt-anticheat:detection', 'speedhack', speed)
            end
            
            if IsPedInAnyVehicle(ped, false) then
                local vehicle = GetVehiclePedIsIn(ped, false)
                local vehSpeed = GetEntitySpeed(vehicle) * 3.6
                if vehSpeed > Config.MaxVehicleSpeed then
                    TriggerServerEvent('pt-anticheat:detection', 'vehicle_speedhack', vehSpeed)
                end
            end
            
            Wait(2000)
        end
    end)
end

-- Verificações de teleport
if Config.TeleportHack then
    local lastPos = nil
    CreateThread(function()
        while true do
            local ped = PlayerPedId()
            local pos = GetEntityCoords(ped)
            
            if lastPos then
                local distance = #(pos - lastPos)
                if distance > Config.TeleportDistance and not IsPedInAnyVehicle(ped, false) then
                    TriggerServerEvent('pt-anticheat:detection', 'teleport', distance)
                end
            end
            
            lastPos = pos
            Wait(1000)
        end
    end)
end

-- Verificações de god mode
if Config.GodMode then
    CreateThread(function()
        while true do
            local ped = PlayerPedId()
            if GetPlayerInvincible(PlayerId()) then
                TriggerServerEvent('pt-anticheat:detection', 'godmode', 'invincible')
            end
            Wait(Config.DamageCheck * 1000)
        end
    end)
end

-- Verificações de no-clip
if Config.NoClip then
    CreateThread(function()
        while true do
            local ped = PlayerPedId()
            if not IsPedInAnyVehicle(ped, false) then
                local collision = HasEntityCollidedWithAnything(ped)
                local coords = GetEntityCoords(ped)
                local ground = GetGroundZFor_3dCoord(coords.x, coords.y, coords.z, false)
                
                if coords.z > ground + 50 and not collision then
                    TriggerServerEvent('pt-anticheat:detection', 'noclip', coords.z - ground)
                end
            end
            Wait(3000)
        end
    end)
end
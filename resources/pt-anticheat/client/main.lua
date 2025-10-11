local QBCore = exports['qb-core']:GetCoreObject()

-- Detetar injeção de menus, noclip, super jump, speed, godmode, etc.
-- Função para detetar menus conhecidos (exemplo)
local knownMenus = {
    'LynxEvo', 'Brutan', 'RedEngine', 'Dumper', 'HamMafia', 'TiagoMenu', 'LuxuryMenu', 'Gatekeeper', 'InSec', 'Eulen', 'Fallout', 'Rena', 'Athena', 'Dopamine', 'Desudo', 'D0pamine', 'Dumper', 'Hammenu', 'Lumia', 'SwagMenu', 'Absolute', 'KekMenu', 'Dopamine', 'Dumper', 'Hammenu', 'Lumia', 'SwagMenu', 'Absolute', 'KekMenu'
}

CreateThread(function()
    while true do
        Wait(5000)
        local ped = PlayerPedId()
        if GetEntityHealth(ped) > 200 then
            TriggerServerEvent('pt-anticheat:godmode')
        end
        if IsPedJumping(ped) and GetEntityHeightAboveGround(ped) > 5.0 then
            TriggerServerEvent('pt-anticheat:superjump')
        end
        if IsPedFalling(ped) and GetEntitySpeed(ped) > 20.0 then
            TriggerServerEvent('pt-anticheat:speed')
        end
        -- Noclip detection (experimental)
        if not IsPedInAnyVehicle(ped, false) then
            local pos = GetEntityCoords(ped)
            Wait(1000)
            local newPos = GetEntityCoords(ped)
            if #(pos - newPos) > 30.0 then
                TriggerServerEvent('pt-anticheat:noclip')
            end
        end
        -- Menu injection detection (memory scan for known menus)
        for _, menu in ipairs(knownMenus) do
            if _G[menu] ~= nil then
                TriggerServerEvent('pt-anticheat:menuinjection', menu)
            end
        end
    end
end)

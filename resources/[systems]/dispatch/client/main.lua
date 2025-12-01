local emergencyJobs = {
    psp = true,
    gnr = true,
    inem = true,
    bombeiros = true
}

RegisterNetEvent('dispatch:receiveCall', function(caller, message, coords)
    TriggerEvent('rp_core:notify', _U('emergency_call', caller, message), 'warning')
    if coords and coords.x then
        SetNewWaypoint(coords.x, coords.y)
    end
end)

RegisterNetEvent('dispatch:unitResponding', function(message)
    TriggerEvent('rp_core:notify', message, 'info')
end)

RegisterCommand('responder', function(_, args)
    local data = exports['rp_core']:GetPlayerData()
    if not data or not emergencyJobs[data.job or ''] then
        TriggerEvent('rp_core:notify', 'Apenas PSP/GNR/INEM/Bombeiros podem responder via rádio.', 'error')
        return
    end

    local detail = table.concat(args, ' ')
    TriggerServerEvent('dispatch:responding', detail ~= '' and detail or 'em deslocação')
end, false)

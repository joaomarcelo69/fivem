local lastStatus = nil

RegisterNetEvent('rp_core:statusSync', function(status)
    if not status then return end
    lastStatus = status

    local hunger = math.floor((status.hunger or 0.0) + 0.5)
    local thirst = math.floor((status.thirst or 0.0) + 0.5)
    local stress = math.floor((status.stress or 0.0) + 0.5)

    TriggerEvent('rp_core:notify', _U('status_synced', hunger, thirst, stress), 'info')
end)

exports('GetStatus', function()
    return lastStatus
end)

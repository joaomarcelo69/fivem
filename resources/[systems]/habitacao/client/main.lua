RegisterNetEvent('habitacao:setWaypoint', function(coords, label)
    if not coords then return end

    SetNewWaypoint(coords.x + 0.0, coords.y + 0.0)
    TriggerEvent('chat:addMessage', {
        args = { '🏠 Habitação', ('GPS definido para %s.'):format(label or 'imóvel') }
    })
end)

RegisterNetEvent('habitacao:showStorage', function(propertyId, storage)
    TriggerEvent('chat:addMessage', { args = { '🏠 Habitação', ('Armazém de %s possui %d entradas.'):format(propertyId or 'imóvel', storage and #storage or 0) } })
end)

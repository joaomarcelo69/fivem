RegisterNetEvent('comercio:setWaypoint', function(coords, label)
    if not coords then return end
    SetNewWaypoint(coords.x + 0.0, coords.y + 0.0)
    TriggerEvent('chat:addMessage', { args = { '🛒 Comércio', ('GPS definido para %s.'):format(label or 'loja') } })
end)

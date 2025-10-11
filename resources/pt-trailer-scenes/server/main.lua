local ACE = 'trailer.director'

local function allowed(src)
    if src == 0 then return true end
    return IsPlayerAceAllowed(src, ACE)
end

RegisterCommand('trailer_run', function(src)
    if not allowed(src) then
        if src > 0 then TriggerClientEvent('chat:addMessage', src, { args = { '^1Sistema', 'Sem permissão.' } }) end
        return
    end
    TriggerClientEvent('pt-trailer-scenes:run', -1)
    print('[Trailer] Director: run dispatched to all clients')
end, true)

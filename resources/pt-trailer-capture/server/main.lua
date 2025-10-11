local ACE = 'trailer.start'

-- Simple permission check using ACE
local function isAllowed(src)
    if src == 0 then return true end -- console
    return IsPlayerAceAllowed(src, ACE)
end

RegisterCommand('trailer_start', function(src, args)
    if not isAllowed(src) then
        if src > 0 then TriggerClientEvent('chat:addMessage', src, { args = { '^1Sistema', 'Sem permissão.' } }) end
        return
    end
    local target = tonumber(args[1] or '')
    local overlay = GetConvarInt('trailer_default_overlay', 1) == 1
    local opts = { overlay = overlay }
    if target and GetPlayerName(target) ~= nil then
        TriggerClientEvent('pt-trailer:startClient', target, opts)
        print(('[Trailer] Iniciado para %s'):format(target))
    else
        TriggerClientEvent('pt-trailer:startClient', -1, opts)
        print('[Trailer] Iniciado para todos os jogadores')
    end
end, true)

-- Suggestion: bind a key for overlay toggle per client via command if needed

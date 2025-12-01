local emergencyJobs = { 'psp', 'gnr', 'inem', 'bombeiros' }

local function getCore()
    return _G.RP_CORE
end

local function broadcastToEmergency(jobTargets, event, ...)
    for _, target in ipairs(jobTargets) do
        TriggerClientEvent(event, target, ...)
    end
end

RegisterCommand('112', function(source, args)
    local RP = getCore()
    if not RP then return end

    local message = table.concat(args, ' ')
    if message == '' then
        TriggerClientEvent('rp_core:notify', source, 'Descreva a emergência após o comando /112.', 'error')
        return
    end

    local name = GetPlayerName(source) or 'Cidadão'
    local ped = GetPlayerPed(source)
    local coords = GetEntityCoords(ped)
    local payload = { x = coords.x, y = coords.y, z = coords.z }

    local recipients = {}
    for _, job in ipairs(emergencyJobs) do
        for _, playerId in ipairs(RP.getPlayersByJob(job)) do
            table.insert(recipients, playerId)
        end
    end

    broadcastToEmergency(recipients, 'dispatch:receiveCall', name, message, payload)
    TriggerClientEvent('rp_core:notify', source, 'Emergência enviada para PSP e INEM. Aguarde no local.', 'info')
end, false)

RegisterNetEvent('dispatch:responding', function(callDescription)
    local src = source
    local RP = getCore()
    if not RP then return end

    local player = RP.players[src]
    if not player or (player.job ~= 'psp' and player.job ~= 'inem') then
        return
    end

    local message = ('%s (%s) está a responder: %s'):format(GetPlayerName(src) or 'Desconhecido', RP.config.Jobs[player.job].label, callDescription or 'sem detalhes')

    local recipients = {}
    for _, job in ipairs(emergencyJobs) do
        for _, playerId in ipairs(RP.getPlayersByJob(job)) do
            table.insert(recipients, playerId)
        end
    end

    broadcastToEmergency(recipients, 'dispatch:unitResponding', message)
end)

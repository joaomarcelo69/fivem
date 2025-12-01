local onDuty = {}
local supplies = {}

local function getCore()
    return _G.RP_CORE
end

RegisterCommand('inem_servico', function(source)
    local RP = getCore()
    if not RP then return end

    local player = RP.players[source]
    if not player or player.job ~= 'inem' then
        TriggerClientEvent('rp_core:notify', source, 'Apenas profissionais INEM podem usar este comando.', 'error')
        return
    end

    onDuty[source] = not onDuty[source]
    if onDuty[source] then
        supplies[source] = INEMConfig.supplies or 5
    else
        supplies[source] = 0
    end

    TriggerClientEvent('inem:setDuty', source, onDuty[source], supplies[source] or 0)
end, false)

RegisterCommand('inem_tratar', function(source, args)
    local RP = getCore()
    if not RP then return end

    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, 'Precisa estar de serviço e com material médico.', 'error')
        return
    end

    if (supplies[source] or 0) <= 0 then
        TriggerClientEvent('rp_core:notify', source, 'Faltam-lhe medikits. Dirija-se ao hospital para reabastecer.', 'warning')
        return
    end

    local target = tonumber(args[1] or '')
    if not target then
        TriggerClientEvent('rp_core:notify', source, 'Indique o ID do paciente: /inem_tratar <id>', 'error')
        return
    end

    if not RP.players[target] then
        TriggerClientEvent('rp_core:notify', source, 'Paciente não encontrado ou offline.', 'error')
        return
    end

    supplies[source] = (supplies[source] or 0) - 1
    TriggerClientEvent('inem:treatPatient', target, INEMConfig.reviveHealth or 120)
    TriggerClientEvent('rp_core:notify', source, ('Tratamento aplicado. Restam %s kits.'):format(supplies[source]), 'success')
end, false)

RegisterCommand('inem_restock', function(source)
    local RP = getCore()
    if not RP then return end

    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, 'Entre ao serviço antes de reabastecer.', 'error')
        return
    end

    supplies[source] = INEMConfig.supplies or 5
    TriggerClientEvent('rp_core:notify', source, 'Material médico reabastecido.', 'success')
    TriggerClientEvent('inem:setDuty', source, true, supplies[source])
end, false)

RegisterCommand('inem_pedido', function(source, args)
    local RP = getCore()
    if not RP then return end

    local player = RP.players[source]
    if not player or player.job ~= 'inem' then
        TriggerClientEvent('rp_core:notify', source, 'Apenas o INEM pode divulgar disponibilidade.', 'error')
        return
    end

    local message = table.concat(args, ' ')
    local recipients = {}
    for _, id in ipairs(RP.getPlayersByJob('psp')) do
        table.insert(recipients, id)
    end
    for _, id in ipairs(RP.getPlayersByJob('inem')) do
        table.insert(recipients, id)
    end

    for _, target in ipairs(recipients) do
        TriggerClientEvent('rp_core:notify', target, ('🚑 Informação INEM: %s'):format(message), 'info')
    end
end, false)

AddEventHandler('playerDropped', function()
    local src = source
    onDuty[src] = nil
    supplies[src] = nil
end)

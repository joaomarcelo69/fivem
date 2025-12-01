local onDuty = {}

local function getCore()
    return _G.RP_CORE
end

RegisterCommand('psp_servico', function(source)
    local RP = getCore()
    if not RP then return end

    local player = RP.players[source]
    if not player or player.job ~= 'psp' then
        TriggerClientEvent('rp_core:notify', source, 'Apenas agentes PSP podem usar este comando.', 'error')
        return
    end

    onDuty[source] = not onDuty[source]
    TriggerClientEvent('psp:setDuty', source, onDuty[source], PSPConfig)

    local status = onDuty[source] and 'em serviço' or 'fora de serviço'
    TriggerClientEvent('rp_core:notify', source, ('Está agora %s.'):format(status), 'success')
end, false)

RegisterCommand('psp_reforcos', function(source, args)
    local RP = getCore()
    if not RP then return end

    local player = RP.players[source]
    if not player or player.job ~= 'psp' or not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, 'Necessita estar de serviço na PSP.', 'error')
        return
    end

    local message = table.concat(args, ' ')
    if message == '' then
        TriggerClientEvent('rp_core:notify', source, 'Descreva a ocorrência após o comando.', 'error')
        return
    end

    local targets = RP.getPlayersByJob('psp')
    for _, target in ipairs(targets) do
        TriggerClientEvent('psp:receiveDispatch', target, GetPlayerName(source), message)
    end
end, false)

RegisterCommand('psp_multar', function(source, args)
    local RP = getCore()
    if not RP then return end

    local player = RP.players[source]
    if not player or player.job ~= 'psp' or not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, 'Necessita estar de serviço na PSP.', 'error')
        return
    end

    local target = tonumber(args[1] or '')
    local amount = tonumber(args[2] or '')
    local reason = table.concat(args, ' ', 3)
    local limits = PSPConfig.fineLimits or {}

    if not target or not amount or amount <= 0 then
        TriggerClientEvent('rp_core:notify', source, _U('psp_fine_invalid'), 'error')
        return
    end

    amount = math.floor(amount)

    if limits.min and amount < limits.min then
        amount = limits.min
    end

    if limits.max and amount > limits.max then
        TriggerClientEvent('rp_core:notify', source, _U('psp_fine_max', limits.max), 'error')
        return
    end

    if not RP.players[target] then
        TriggerClientEvent('rp_core:notify', source, 'Cidadão não encontrado.', 'error')
        return
    end

    local ok, message = RP.addMoney(target, -amount, 'bank', { notify = false })
    if not ok then
        ok, message = RP.addMoney(target, -amount, 'money', { notify = false })
    end

    if not ok then
        TriggerClientEvent('rp_core:notify', source, message or 'Não foi possível cobrar a coima.', 'error')
        return
    end

    local officerName = GetPlayerName(source) or 'Agente PSP'
    local targetName = GetPlayerName(target) or ('Cidadão #' .. target)
    local detail = reason ~= '' and reason or 'Infração rodoviária'

    local treasuryRate = limits.treasuryRate or 0.75
    if RP.adjustLedger and treasuryRate and treasuryRate > 0 then
        RP.adjustLedger('treasury', math.floor(amount * treasuryRate))
        RP.adjustLedger('municipal', math.floor(amount * (1 - treasuryRate)))
    end

    TriggerClientEvent('rp_core:notify', source, _U('psp_fine_success', amount, targetName, detail), 'success')
    TriggerClientEvent('rp_core:notify', target, _U('psp_fine_received', amount, officerName, detail), 'error')
end, false)

AddEventHandler('playerDropped', function()
    onDuty[source] = nil
end)

local onDuty = {}
local activeTrips = {}

math.randomseed(os.time() + GetHashKey('comboios'))

local function getCore()
    return _G.RP_CORE
end

local function getPlayerAndJob(src)
    local RP = getCore()
    if not RP then return nil, nil end
    local player = RP.players[src]
    if not player then return nil, nil end
    return player, player.job
end

local function isAuthorised(src)
    local _, job = getPlayerAndJob(src)
    if not job then return false end

    for _, allowed in ipairs(ComboiosConfig.allowedJobs or {}) do
        if job == allowed then
            return true
        end
    end

    return false
end

local function listLines()
    local labels = {}
    for key, line in pairs(ComboiosConfig.lines or {}) do
        table.insert(labels, string.format('%s (%s)', line.label or key, key))
    end
    table.sort(labels)
    return table.concat(labels, ', ')
end

local function pickLine(requested)
    local lines = ComboiosConfig.lines or {}
    if requested and lines[requested] then
        return requested, lines[requested]
    end

    local keys = {}
    for id in pairs(lines) do
        table.insert(keys, id)
    end

    if #keys == 0 then
        return nil, nil
    end

    local chosen = keys[math.random(1, #keys)]
    return chosen, lines[chosen]
end

local function finishTrip(src, state, reason)
    activeTrips[src] = nil

    if reason == 'cancel' then
        TriggerClientEvent('rp_core:notify', src, _U('comboios_trip_cancelled'), 'info')
    else
        local RP = getCore()
        local stopsServed = state and state.serviced or 0
        local total = (ComboiosConfig.reward.base or 0) + stopsServed * (ComboiosConfig.reward.perStop or 0)
        if state and state.completed then
            total = total + (ComboiosConfig.reward.completionBonus or 0)
        end

        if RP then
            RP.addMoney(src, total, 'bank', { notify = true })
            if RP.adjustLedger then
                RP.adjustLedger('transport', math.floor(total * 0.08))
                RP.adjustLedger('treasury', math.floor(total * 0.12))
            end
        end

        TriggerClientEvent('rp_core:notify', src, _U('comboios_trip_complete', total), 'success')
    end

    TriggerClientEvent('comboios:finishTrip', src)
end

RegisterCommand('comboios_servico', function(source)
    if not isAuthorised(source) then
        TriggerClientEvent('rp_core:notify', source, _U('comboios_not_on_job'), 'error')
        return
    end

    onDuty[source] = not onDuty[source]
    activeTrips[source] = nil

    TriggerClientEvent('comboios:setDuty', source, onDuty[source], ComboiosConfig)

    if onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, _U('comboios_duty_on'), 'success')
        TriggerClientEvent('rp_core:notify', source, _U('comboios_line_list', listLines()), 'info')
    else
        TriggerClientEvent('rp_core:notify', source, _U('comboios_duty_off'), 'info')
    end
end, false)

RegisterCommand('comboios_linha', function(source, args)
    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, _U('comboios_not_on_duty'), 'error')
        return
    end

    if activeTrips[source] then
        TriggerClientEvent('rp_core:notify', source, _U('comboios_already_on_route'), 'warning')
        return
    end

    local desired = args and args[1] and string.lower(args[1]) or nil
    if desired and not ComboiosConfig.lines[desired] then
        TriggerClientEvent('rp_core:notify', source, _U('comboios_line_invalid', desired, listLines()), 'error')
        return
    end

    local lineId, line = pickLine(desired)
    if not lineId or not line then
        TriggerClientEvent('rp_core:notify', source, 'Nenhuma linha configurada para Comboios de Portugal.', 'error')
        return
    end

    activeTrips[source] = {
        id = lineId,
        line = line,
        index = 1,
        serviced = 0,
        completed = false
    }

    TriggerClientEvent('comboios:startTrip', source, lineId, line, ComboiosConfig)
    TriggerClientEvent('rp_core:notify', source, _U('comboios_line_assigned', line.label or lineId), 'success')
end, false)

RegisterCommand('comboios_cancelar', function(source)
    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, _U('comboios_not_on_duty'), 'error')
        return
    end

    if not activeTrips[source] then
        TriggerClientEvent('rp_core:notify', source, _U('comboios_no_active_route'), 'info')
        return
    end

    finishTrip(source, activeTrips[source], 'cancel')
end, false)

RegisterNetEvent('comboios:stopServiced', function(stopIndex)
    local src = source
    local state = activeTrips[src]

    if not state or not onDuty[src] then
        TriggerClientEvent('rp_core:notify', src, _U('comboios_not_on_duty'), 'error')
        return
    end

    if stopIndex ~= state.index then
        TriggerClientEvent('rp_core:notify', src, 'Paragem fora de ordem. Consulte o despacho.', 'error')
        return
    end

    state.serviced = state.serviced + 1
    state.index = state.index + 1

    local nextStop = state.line.stops[state.index]
    if nextStop then
        TriggerClientEvent('comboios:nextStop', src, state.index, nextStop)
        TriggerClientEvent('rp_core:notify', src, _U('comboios_stop_serviced', state.serviced), 'info')
    else
        state.completed = true
        finishTrip(src, state)
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    onDuty[src] = nil
    activeTrips[src] = nil
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end

    for src in pairs(onDuty) do
        TriggerClientEvent('comboios:finishTrip', src)
    end
end)

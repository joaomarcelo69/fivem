local onDuty = {}

math.randomseed(os.time() + GetHashKey('bombeiros'))

local function getCore()
    return _G.RP_CORE
end

local function ensureBombeiro(source)
    local RP = getCore()
    if not RP then return false end

    local player = RP.players[source]
    return player and player.job == 'bombeiros'
end

local function getOnDutyPlayers()
    local RP = getCore()
    if not RP then return {} end

    local players = {}
    for _, id in ipairs(RP.getPlayersByJob('bombeiros')) do
        if onDuty[id] then
            table.insert(players, id)
        end
    end
    return players
end

local function broadcastIncident(caller, payload, targets)
    local RP = getCore()
    if not RP then return false end

    local recipients = targets or getOnDutyPlayers()
    if #recipients == 0 then
        return false
    end

    for _, target in ipairs(recipients) do
        TriggerClientEvent('bombeiros:dispatch', target, caller, payload, BombeirosConfig)
    end
    return true
end

local function nearestHydrant(source)
    local ped = GetPlayerPed(source)
    local coords = GetEntityCoords(ped)
    local closest = nil
    local closestDist = 9999.0

    for _, hydrant in ipairs(BombeirosConfig.hydrants or {}) do
        local dist = #(coords - hydrant)
        if dist < closestDist then
            closestDist = dist
            closest = hydrant
        end
    end

    return closest, closestDist
end

local function formatVehicleList()
    local entries = {}
    for id, info in pairs(BombeirosConfig.vehicles or {}) do
        table.insert(entries, ('%s (%s)'):format(id, info.label or 'viatura'))
    end
    table.sort(entries)
    return table.concat(entries, ', ')
end

RegisterCommand('bombeiros_servico', function(source)
    local RP = getCore()
    if not RP then return end

    if not ensureBombeiro(source) then
        TriggerClientEvent('rp_core:notify', source, 'Apenas bombeiros sapadores podem usar este comando.', 'error')
        return
    end

    onDuty[source] = not onDuty[source]
    TriggerClientEvent('bombeiros:setDuty', source, onDuty[source], BombeirosConfig)

    if onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, _U('bombeiros_service_on'), 'success')
    else
        TriggerClientEvent('rp_core:notify', source, _U('bombeiros_service_off'), 'info')
    end
end, false)

RegisterCommand('bombeiros_alerta', function(source, args)
    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, _U('bombeiros_not_on_duty'), 'error')
        return
    end

    local description = table.concat(args, ' ')
    if description == '' then
        description = 'Incêndio urbano ativo'
    end

    local ped = GetPlayerPed(source)
    local coords = GetEntityCoords(ped)
    local payload = {
        x = coords.x,
        y = coords.y,
        z = coords.z,
        description = description,
        label = 'Ocorrência reportada | ' .. (GetPlayerName(source) or 'Cidadão'),
        sprite = 436,
        colour = 1,
        radius = BombeirosConfig.incidentRadius
    }

    if broadcastIncident(GetPlayerName(source) or 'Cidadão', payload) then
        TriggerClientEvent('rp_core:notify', source, _U('bombeiros_alert_sent'), 'success')
    else
        TriggerClientEvent('rp_core:notify', source, _U('bombeiros_no_units'), 'error')
    end
end, false)

RegisterCommand('bombeiros_encerrar', function(source)
    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, _U('bombeiros_not_on_duty'), 'error')
        return
    end

    for _, target in ipairs(getOnDutyPlayers()) do
        TriggerClientEvent('bombeiros:clearIncident', target)
    end

    TriggerClientEvent('rp_core:notify', source, _U('bombeiros_call_clear'), 'success')
end, false)

RegisterCommand('bombeiros_reabastecer', function(source)
    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, _U('bombeiros_not_on_duty'), 'error')
        return
    end

    local hydrant, dist = nearestHydrant(source)
    if not hydrant or dist > 6.0 then
        TriggerClientEvent('rp_core:notify', source, 'Procure um hidrante sinalizado para reabastecer.', 'error')
        return
    end

    TriggerClientEvent('bombeiros:refillVehicle', source, hydrant)
    TriggerClientEvent('rp_core:notify', source, _U('bombeiros_hydrant_refill'), 'success')
end, false)

RegisterCommand('bombeiros_viatura', function(source, args)
    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, _U('bombeiros_not_on_duty'), 'error')
        return
    end

    if not args or not args[1] then
        TriggerClientEvent('rp_core:notify', source, _U('bombeiros_vehicle_list', formatVehicleList()), 'info')
        return
    end

    local requested = args[1]:lower()
    local entry = BombeirosConfig.vehicles and BombeirosConfig.vehicles[requested]

    if not entry then
        TriggerClientEvent('rp_core:notify', source, _U('bombeiros_vehicle_invalid', requested), 'error')
        return
    end

    TriggerClientEvent('bombeiros:spawnVehicle', source, requested, BombeirosConfig)
end, false)

AddEventHandler('playerDropped', function()
    onDuty[source] = nil
end)

CreateThread(function()
    while true do
        local cfg = BombeirosConfig.autoIncidents
        if not cfg or not cfg.enabled then
            Wait(60000)
        else
            local minInterval = cfg.minInterval or 600000
            local maxInterval = cfg.maxInterval or 900000
            if maxInterval < minInterval then
                maxInterval = minInterval
            end
            Wait(math.random(minInterval, maxInterval))

            local onDutyPlayers = getOnDutyPlayers()
            if #onDutyPlayers == 0 then
                goto continue
            end

            if cfg.probability and math.random() > cfg.probability then
                goto continue
            end

            local pools = {}
            for category, list in pairs(BombeirosConfig.incidentLocations or {}) do
                for _, entry in ipairs(list) do
                    table.insert(pools, {
                        label = entry.label,
                        description = entry.description,
                        coords = entry.coords,
                        sprite = entry.sprite,
                        colour = entry.colour,
                        radius = entry.radius,
                        scale = entry.scale,
                        category = category
                    })
                end
            end

            if #pools == 0 then
                goto continue
            end

            local incident = pools[math.random(1, #pools)]
            local coords = incident.coords or vector3(0.0, 0.0, 0.0)
            local payload = {
                x = coords.x,
                y = coords.y,
                z = coords.z,
                description = incident.description,
                label = incident.label,
                sprite = incident.sprite,
                colour = incident.colour,
                radius = incident.radius or BombeirosConfig.incidentRadius,
                scale = incident.scale
            }

            broadcastIncident('Central 112', payload, onDutyPlayers)
        end
        ::continue::
        Wait(5000)
    end
end)

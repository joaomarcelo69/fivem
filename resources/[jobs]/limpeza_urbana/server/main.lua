local onDuty = {}
local activeRoutes = {}
local selectedVehicle = {}

math.randomseed(os.time() + GetHashKey('limpeza_urbana'))

local function getCore()
    return _G.RP_CORE
end

local function getPlayerAndJob(source)
    local RP = getCore()
    if not RP then return nil, nil end

    local player = RP.players[source]
    if not player then return nil, nil end

    return player, player.job
end

local function isAuthorised(source)
    local _, job = getPlayerAndJob(source)
    if not job then return false end

    for _, authorised in ipairs(LimpezaConfig.allowedJobs or {}) do
        if job == authorised then
            return true
        end
    end

    return false
end

local function vehicleMatchesJob(entry, job)
    if not entry or not job then return false end

    if not entry.jobs or #entry.jobs == 0 then
        return true
    end

    for _, allowed in ipairs(entry.jobs) do
        if allowed == job then
            return true
        end
    end

    return false
end

local function getFleet()
    return (LimpezaConfig.depot and LimpezaConfig.depot.fleet) or {}
end

local function getFleetEntry(id)
    if not id then return nil end

    for _, entry in ipairs(getFleet()) do
        if entry.id == id then
            return entry
        end
    end

    return nil
end

local function getVehicleLabel(entry)
    if not entry then return 'viatura municipal' end
    return entry.label or entry.id or 'viatura municipal'
end

local function resolveVehicle(source, preferredId)
    local player, job = getPlayerAndJob(source)
    if not player then return nil end

    if preferredId then
        local preferred = getFleetEntry(preferredId)
        if preferred and vehicleMatchesJob(preferred, job) then
            return preferred
        end
    end

    for _, entry in ipairs(getFleet()) do
        if vehicleMatchesJob(entry, job) then
            return entry
        end
    end

    if LimpezaConfig.depot and LimpezaConfig.depot.vehicle then
        return LimpezaConfig.depot.vehicle
    end

    return nil
end

local function buildFleetList()
    local labels = {}
    for _, entry in ipairs(getFleet()) do
        table.insert(labels, string.format('%s (%s)', entry.id, getVehicleLabel(entry)))
    end

    if #labels == 0 then
        return 'nenhuma viatura registada'
    end

    return table.concat(labels, ', ')
end

local function chooseRoute()
    local routes = {}
    for id in pairs(LimpezaConfig.routes or {}) do
        table.insert(routes, id)
    end

    if #routes == 0 then
        return nil, nil
    end

    local routeId = routes[math.random(1, #routes)]
    return routeId, LimpezaConfig.routes[routeId]
end

local function assignRoute(source)
    local routeId, route = chooseRoute()
    if not route then
        TriggerClientEvent('rp_core:notify', source, 'Não existem circuitos atribuídos.', 'error')
        return
    end

    activeRoutes[source] = {
        routeId = routeId,
        route = route,
        index = 1,
        collected = 0,
        stage = 'active'
    }

    TriggerClientEvent('limpeza:startRoute', source, routeId, route, LimpezaConfig)
    TriggerClientEvent('rp_core:notify', source, _U('limpeza_route_assigned', route.label), 'info')
end

RegisterCommand('limpeza_servico', function(source)
    local RP = getCore()
    if not RP then return end

    if not isAuthorised(source) then
        TriggerClientEvent('rp_core:notify', source, _U('limpeza_not_on_job'), 'error')
        return
    end

    onDuty[source] = not onDuty[source]
    activeRoutes[source] = nil

    if onDuty[source] then
        selectedVehicle[source] = resolveVehicle(source)
        TriggerClientEvent('limpeza:setDuty', source, true, LimpezaConfig, selectedVehicle[source])

        if selectedVehicle[source] then
            TriggerClientEvent('rp_core:notify', source, _U('limpeza_vehicle_spawned', getVehicleLabel(selectedVehicle[source])), 'success')
        else
            TriggerClientEvent('rp_core:notify', source, _U('limpeza_vehicle_unavailable'), 'error')
        end
    else
        selectedVehicle[source] = nil
        TriggerClientEvent('limpeza:setDuty', source, false, LimpezaConfig, nil)
    end
end, false)

RegisterCommand('limpeza_rota', function(source)
    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, _U('limpeza_not_on_duty'), 'error')
        return
    end

    if activeRoutes[source] then
        TriggerClientEvent('rp_core:notify', source, 'Conclua primeiro a rota atual.', 'warning')
        return
    end

    assignRoute(source)
end, false)

RegisterCommand('limpeza_viatura', function(source, args)
    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, _U('limpeza_not_on_duty'), 'error')
        return
    end

    if not isAuthorised(source) then
        TriggerClientEvent('rp_core:notify', source, _U('limpeza_not_on_job'), 'error')
        return
    end

    local desired = args and args[1] and string.lower(args[1]) or nil
    if not desired then
        TriggerClientEvent('rp_core:notify', source, _U('limpeza_vehicle_list', buildFleetList()), 'info')
        return
    end

    local entry = getFleetEntry(desired)
    local _, job = getPlayerAndJob(source)

    if not entry then
        TriggerClientEvent('rp_core:notify', source, _U('limpeza_vehicle_invalid', desired, buildFleetList()), 'error')
        return
    end

    if not vehicleMatchesJob(entry, job) then
        TriggerClientEvent('rp_core:notify', source, _U('limpeza_vehicle_forbidden'), 'error')
        return
    end

    selectedVehicle[source] = entry
    TriggerClientEvent('limpeza:setVehicle', source, entry, true)
    TriggerClientEvent('rp_core:notify', source, _U('limpeza_vehicle_switch', getVehicleLabel(entry)), 'success')
end, false)

RegisterNetEvent('limpeza:binCollected', function()
    local src = source
    local state = activeRoutes[src]
    if not state or state.stage ~= 'active' then
        TriggerClientEvent('rp_core:notify', src, _U('limpeza_not_on_duty'), 'error')
        return
    end

    local route = state.route
    if not route or not route.bins then return end

    local index = state.index
    local currentCoords = route.bins[index]
    if not currentCoords then
        return
    end

    state.index = state.index + 1
    state.collected = state.collected + 1

    local RP = getCore()
    if RP then
        RP.addMoney(src, LimpezaConfig.rewardPerBin or 40, 'money', { notify = false })
        TriggerClientEvent('rp_core:notify', src, _U('limpeza_bin_reward', LimpezaConfig.rewardPerBin or 40), 'success')
        if RP.adjustLedger then
            RP.adjustLedger('municipal', math.floor((LimpezaConfig.rewardPerBin or 40) * 0.2))
        end
    end

    if route.bins[state.index] then
        TriggerClientEvent('limpeza:advanceRoute', src, state.index, route.bins[state.index])
    else
        state.stage = 'return'
        TriggerClientEvent('limpeza:routeFinished', src, LimpezaConfig.depot.returnPoint)
        TriggerClientEvent('rp_core:notify', src, _U('limpeza_return_depot'), 'info')
    end
end)

RegisterNetEvent('limpeza:finalizar', function()
    local src = source
    local state = activeRoutes[src]
    if not state or state.stage ~= 'return' then
        TriggerClientEvent('rp_core:notify', src, _U('limpeza_not_on_duty'), 'error')
        return
    end

    local ped = GetPlayerPed(src)
    local coords = GetEntityCoords(ped)
    local returnPoint = LimpezaConfig.depot and LimpezaConfig.depot.returnPoint
    if not returnPoint or #(coords - returnPoint) > 6.0 then
        TriggerClientEvent('rp_core:notify', src, _U('limpeza_finish_too_far'), 'error')
        return
    end

    local RP = getCore()
    if RP then
        local bonus = LimpezaConfig.completionBonus or 200
        RP.addMoney(src, bonus, 'bank', { notify = true })
        if RP.adjustLedger then
            RP.adjustLedger('treasury', math.floor(bonus * 0.1))
        end
    end

    TriggerClientEvent('rp_core:notify', src, _U('limpeza_shift_complete'), 'success')
    TriggerClientEvent('limpeza:reset', src)
    activeRoutes[src] = nil
end)

AddEventHandler('playerDropped', function()
    onDuty[source] = nil
    activeRoutes[source] = nil
    selectedVehicle[source] = nil
end)

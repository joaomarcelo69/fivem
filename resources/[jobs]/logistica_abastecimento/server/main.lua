local onDuty = {}
local activeDeliveries = {}

math.randomseed(os.time() + GetHashKey('logistica_abastecimento'))

local function getCore()
    return _G.RP_CORE
end

local function isAuthorised(source)
    local RP = getCore()
    if not RP then return false end

    local player = RP.players[source]
    if not player then return false end

    for _, job in ipairs(LogisticaConfig.allowedJobs or {}) do
        if player.job == job then
            return true
        end
    end

    return false
end

local function chooseDelivery()
    local routes = LogisticaConfig.deliveries or {}
    local keys = {}
    for id in pairs(routes) do
        table.insert(keys, id)
    end

    if #keys == 0 then
        return nil, nil
    end

    local routeId = keys[math.random(1, #keys)]
    return routeId, routes[routeId]
end

local function buildManifest(route)
    local manifest = {}
    local totalCrates = 0

    for item, range in pairs(route.manifest or {}) do
        local min = math.max(0, math.floor(range.min or 0))
        local max = math.max(min, math.floor(range.max or min))
        local amount = math.random(min, max)
        manifest[item] = amount
        totalCrates = totalCrates + amount
    end

    return manifest, totalCrates
end

local function startDelivery(source)
    local routeId, route = chooseDelivery()
    if not route then
        TriggerClientEvent('rp_core:notify', source, 'Não existem rotas disponíveis neste turno.', 'error')
        return
    end

    local manifest, totalCrates = buildManifest(route)
    local payout = (LogisticaConfig.reward and LogisticaConfig.reward.base or 500) + (LogisticaConfig.reward and LogisticaConfig.reward.perCrate or 10) * totalCrates

    activeDeliveries[source] = {
        routeId = routeId,
        route = route,
        manifest = manifest,
        stage = 'pickup',
        crates = totalCrates,
        payout = payout
    }

    TriggerClientEvent('logistica:startDelivery', source, routeId, route, manifest, totalCrates, payout, LogisticaConfig)
    TriggerClientEvent('rp_core:notify', source, _U('logistica_manifest_ready', route.label), 'info')
end

RegisterCommand('logistica_servico', function(source)
    local RP = getCore()
    if not RP then return end

    if not isAuthorised(source) then
        TriggerClientEvent('rp_core:notify', source, _U('logistica_not_on_job'), 'error')
        return
    end

    onDuty[source] = not onDuty[source]
    activeDeliveries[source] = nil

    TriggerClientEvent('logistica:setDuty', source, onDuty[source], LogisticaConfig)
end, false)

RegisterCommand('logistica_manifesto', function(source)
    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, _U('logistica_not_on_job'), 'error')
        return
    end

    if activeDeliveries[source] then
        TriggerClientEvent('rp_core:notify', source, 'Termine a entrega atual antes de pedir outro manifesto.', 'warning')
        return
    end

    startDelivery(source)
end, false)

RegisterNetEvent('logistica:loaded', function()
    local src = source
    local state = activeDeliveries[src]
    if not state or state.stage ~= 'pickup' then
        TriggerClientEvent('rp_core:notify', src, _U('logistica_not_on_job'), 'error')
        return
    end

    state.stage = 'delivery'
    TriggerClientEvent('logistica:setStage', src, 'delivery', state.route, LogisticaConfig)
    TriggerClientEvent('rp_core:notify', src, _U('logistica_loaded', state.route.label), 'success')
end)

RegisterNetEvent('logistica:delivered', function()
    local src = source
    local state = activeDeliveries[src]
    if not state or state.stage ~= 'delivery' then
        TriggerClientEvent('rp_core:notify', src, _U('logistica_not_on_job'), 'error')
        return
    end

    local ok, data = exports['comercio']:RestockShop(state.route.shopId, state.manifest)
    if not ok then
        TriggerClientEvent('rp_core:notify', src, _U('logistica_restock_failed', data or 'erro desconhecido'), 'error')
        return
    end

    for _, entry in ipairs(data.summary or {}) do
        TriggerClientEvent('rp_core:notify', src, _U('logistica_manifest_item', entry.label or entry.item, entry.added, entry.new), 'info')
    end

    state.stage = 'return'
    TriggerClientEvent('logistica:setStage', src, 'return', LogisticaConfig)
    TriggerClientEvent('rp_core:notify', src, _U('logistica_delivered', state.route.label), 'success')
end)

RegisterNetEvent('logistica:finalize', function()
    local src = source
    local state = activeDeliveries[src]
    if not state or state.stage ~= 'return' then
        TriggerClientEvent('rp_core:notify', src, _U('logistica_not_on_job'), 'error')
        return
    end

    local RP = getCore()
    if RP then
        RP.addMoney(src, state.payout, 'bank', { notify = true })
        if RP.adjustLedger then
            RP.adjustLedger('treasury', math.floor(state.payout * 0.15))
            RP.adjustLedger('socialSecurity', math.floor(state.payout * 0.04))
        end
    end

    TriggerClientEvent('rp_core:notify', src, _U('logistica_bonus_paid', state.payout), 'success')
    TriggerClientEvent('logistica:complete', src)
    activeDeliveries[src] = nil
end)

AddEventHandler('playerDropped', function()
    onDuty[source] = nil
    activeDeliveries[source] = nil
end)

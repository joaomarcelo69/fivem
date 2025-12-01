local RP = nil
local hubs = {}

local function refreshConfig()
    RP = _G.RP_CORE
    hubs = (RP and RP.config and RP.config.JobSites) or {}
end

local function ensureCore()
    if RP then return end
    refreshConfig()
end

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == 'rp_core' or resourceName == GetCurrentResourceName() then
        refreshConfig()
    end
end)

RegisterNetEvent('job_hubs:requestConfig', function()
    ensureCore()
    TriggerClientEvent('job_hubs:setConfig', source, hubs)
end)

local function getPlayerJob(source)
    ensureCore()
    if not RP or not RP.ensurePlayer then return nil end

    local player = RP.ensurePlayer(source)
    return player and player.job or nil
end

local function getCoords(source)
    local ped = GetPlayerPed(source)
    if not ped or ped == 0 then return nil end
    return GetEntityCoords(ped)
end

local function distance(a, b)
    return #(a - b)
end

local function nearLocation(source, location, radius)
    local coords = getCoords(source)
    if not coords or not location then return false end

    radius = radius or 6.0
    return distance(coords, location) <= radius
end

local function sendHint(source, message, msgType)
    TriggerClientEvent('rp_core:notify', source, message, msgType or 'info')
end

local function ensureHub(source)
    local job = getPlayerJob(source)
    if not job then
        sendHint(source, 'Precisa de ter um emprego para aceder ao hub.', 'error')
        return nil, nil
    end

    local hub = hubs[job]
    if not hub then
        sendHint(source, 'Não existe um hub configurado para o seu emprego.', 'error')
        return nil, nil
    end

    return job, hub
end

RegisterCommand('jobkit', function(source)
    local job, hub = ensureHub(source)
    if not hub then return end

    local locker = hub.locker or hub.duty
    if not locker then
        sendHint(source, 'O seu hub não tem cacifo configurado.', 'error')
        return
    end

    if not nearLocation(source, locker, 5.5) then
        sendHint(source, 'Aproxime-se do cacifo do seu posto para levantar o kit.', 'error')
        return
    end

    if not hub.items or #hub.items == 0 then
        sendHint(source, 'Não existem itens configurados para este emprego.', 'error')
        return
    end

    for _, entry in ipairs(hub.items) do
        local ok, message = exports['inventory']:AddItem(source, entry.name, entry.count or 1, entry.metadata or {})
        if not ok then
            sendHint(source, message or ('Não foi possível atribuir %s.'):format(entry.name), 'error')
            return
        end
    end

    sendHint(source, 'Kit profissional atribuído com sucesso.', 'success')
end, false)

RegisterCommand('jobviatura', function(source, args)
    local job, hub = ensureHub(source)
    if not hub then return end

    if not hub.garage or not hub.vehicles then
        sendHint(source, 'Não existe garagem configurada para este emprego.', 'error')
        return
    end

    if not nearLocation(source, hub.garage, 9.0) then
        sendHint(source, 'Dirija-se à garagem do posto para levantar uma viatura de serviço.', 'error')
        return
    end

    if #hub.vehicles == 0 then
        sendHint(source, 'Não existem viaturas configuradas neste hub.', 'error')
        return
    end

    local requestedId = args[1]
    local vehicleCfg = nil

    if requestedId then
        for _, cfg in ipairs(hub.vehicles) do
            if cfg.id == requestedId then
                vehicleCfg = cfg
                break
            end
        end
    else
        vehicleCfg = hub.vehicles[1]
    end

    if not vehicleCfg then
        local available = {}
        for _, cfg in ipairs(hub.vehicles) do
            table.insert(available, cfg.id)
        end
        sendHint(source, ('Escolha uma viatura válida: %s'):format(table.concat(available, ', ')), 'error')
        return
    end

    TriggerClientEvent('job_hubs:spawnVehicle', source, vehicleCfg, hub.garage)
end, false)

RegisterCommand('joblocais', function(source)
    local job, hub = ensureHub(source)
    if not hub then return end

    local vehicles = {}
    for _, cfg in ipairs(hub.vehicles or {}) do
        table.insert(vehicles, ('%s (%s)'):format(cfg.label or cfg.id, cfg.id))
    end

    if #vehicles == 0 then
        table.insert(vehicles, 'Nenhuma viatura definida')
    end

    sendHint(source, ('Posto %s | Use /jobkit no cacifo e /jobviatura [id] na garagem. Viaturas: %s'):format(job, table.concat(vehicles, ' | ')), 'info')
end, false)

RegisterNetEvent('job_hubs:refresh', function()
    refreshConfig()
    TriggerClientEvent('job_hubs:setConfig', source, hubs)
end)

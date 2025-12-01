local configCache = nil
local cooldowns = {}

local registeredEvents = {}

local function registerBlacklistedEvents(cfg)
    if not cfg or not cfg.blacklistedEvents then
        return
    end

    for _, name in ipairs(cfg.blacklistedEvents) do
        if type(name) == 'string' and name ~= '' and not registeredEvents[name] then
            RegisterNetEvent(name)
            AddEventHandler(name, function()
                local src = source
                CancelEvent()
                logFlag(src, 'evento', name)
                kickIfNeeded(src, getConfig(), 'evento proibido')
            end)
            registeredEvents[name] = true
        end
    end
end

local function fetchConfig()
    local RP = _G.RP_CORE
    if RP and RP.config and RP.config.Security and RP.config.Security.AntiCheat then
        local cfg = RP.config.Security.AntiCheat
        registerBlacklistedEvents(cfg)
        return cfg
    end

    local fallback = {
        enabled = true,
        kickOnFlag = true,
        kickMessage = 'Anticheat: comportamento suspeito (%s).',
        godmodeHealth = 200,
        speedThreshold = 16.0,
        weaponBlacklist = {},
        explosionBlacklist = {},
        reportCooldown = 30,
        teleportDistance = 140.0,
        teleportGrace = 6,
        detectInvisible = true,
        noclipSpeed = 13.5,
        noclipHeight = 4.0,
        vehicleAcceleration = {
            enabled = false,
            maxDelta = 22.5
        },
        modelBlacklist = {},
        monitorWeaponGive = true,
        blockClearTasks = true,
        blacklistedEvents = {}
    }

    registerBlacklistedEvents(fallback)
    return fallback
end

local function getConfig()
    if not configCache then
        configCache = fetchConfig()
    end

    return configCache
end

local function formatKickMessage(message, reason)
    if not message or message == '' then
        return ('Anticheat: %s'):format(reason)
    end

    if message:find('%%s') then
        return message:format(reason)
    end

    return ('%s (%s)'):format(message, reason)
end

local function logFlag(source, reason, detail)
    local name = GetPlayerName(source) or ('ID %d'):format(source)
    local suffix = detail and (' -> ' .. detail) or ''
    print(('[ANTICHEAT] %s sinalizado por %s%s'):format(name, reason, suffix))
    TriggerEvent('rp_core:logSecurity', source, reason, detail)
end

local function kickIfNeeded(source, cfg, reason)
    if not source or source == 0 then
        return
    end

    if cfg.kickOnFlag then
        DropPlayer(source, formatKickMessage(cfg.kickMessage, reason))
    end
end

local function recentlyReported(identifier, reason, delay)
    local key = identifier .. ':' .. reason
    local now = os.time()
    local last = cooldowns[key]
    if last and (now - last) < delay then
        return true
    end

    cooldowns[key] = now
    return false
end

AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    configCache = fetchConfig()
end)

AddEventHandler('rp_core:databaseReady', function()
    configCache = fetchConfig()
end)

RegisterNetEvent('rp_anticheat:requestConfig', function()
    local src = source
    TriggerClientEvent('rp_anticheat:config', src, getConfig())
end)

RegisterNetEvent('rp_anticheat:flag', function(reason, detail)
    local src = source
    local cfg = getConfig()
    if not cfg.enabled then
        return
    end

    local identifier = GetPlayerIdentifierByType(src, 'license') or tostring(src)
    local delay = cfg.reportCooldown or 30
    if recentlyReported(identifier, reason, delay) then
        return
    end

    logFlag(src, reason, detail)

    if cfg.kickOnFlag then
        DropPlayer(src, formatKickMessage(cfg.kickMessage, reason))
    else
        local message = (_U and _U('anticheat_violation', reason)) or ('Anticheat: %s'):format(reason)
        TriggerClientEvent('rp_core:notify', src, message, 'error')
    end
end)

AddEventHandler('explosionEvent', function(sender, eventData)
    local cfg = getConfig()
    if not cfg.enabled then
        return
    end

    if not cfg.explosionBlacklist then
        return
    end

    for _, explosionId in ipairs(cfg.explosionBlacklist) do
        if eventData.explosionType == explosionId then
            CancelEvent()
            logFlag(sender, 'explosion', tostring(eventData.explosionType))
            kickIfNeeded(sender, cfg, 'explosion')
            return
        end
    end
end)

local function isModelBlacklisted(model, blacklist)
    if not blacklist then
        return false
    end

    for _, entry in ipairs(blacklist) do
        local hash = type(entry) == 'number' and entry or GetHashKey(entry)
        if model == hash then
            return true, entry
        end
    end

    return false
end

AddEventHandler('entityCreating', function(entity)
    local cfg = getConfig()
    if not cfg.enabled then
        return
    end

    local blacklist = cfg.modelBlacklist
    if not blacklist or #blacklist == 0 then
        return
    end

    local model = GetEntityModel(entity)
    local forbidden, label = isModelBlacklisted(model, blacklist)
    if not forbidden then
        return
    end

    local owner = NetworkGetEntityOwner(entity)
    CancelEvent()
    if DoesEntityExist(entity) then
        DeleteEntity(entity)
    end
    logFlag(owner or 0, 'modelo', tostring(label or model))
    kickIfNeeded(owner, cfg, 'modelo proibido')
end)

AddEventHandler('giveWeaponEvent', function(sender, data)
    local cfg = getConfig()
    if not cfg.enabled or not cfg.monitorWeaponGive then
        return
    end

    if not data or not data.weaponType then
        return
    end

    local hash = data.weaponType
    for _, name in ipairs(cfg.weaponBlacklist or {}) do
        local forbidden = type(name) == 'number' and name or GetHashKey(name)
        if forbidden == hash then
            CancelEvent()
            logFlag(sender, 'arma_bloqueada', tostring(name))
            kickIfNeeded(sender, cfg, 'arma proibida')
            return
        end
    end
end)

AddEventHandler('clearPedTasksEvent', function(sender, data)
    local cfg = getConfig()
    if not cfg.enabled or not cfg.blockClearTasks then
        return
    end

    if not data or not data.immediately then
        return
    end

    CancelEvent()
    logFlag(sender, 'clear_tasks', 'Tentativa de cancelar animações remotamente')
    kickIfNeeded(sender, cfg, 'clear tasks proibido')
end)

RegisterNetEvent('rp_anticheat:blacklistedEvent', function(eventName)
    local src = source
    local cfg = getConfig()
    if not cfg.enabled then
        return
    end

    logFlag(src, 'evento', eventName)
    kickIfNeeded(src, cfg, 'evento proibido')
end)

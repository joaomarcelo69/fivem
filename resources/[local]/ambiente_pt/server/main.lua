local RP = nil
local cooldowns = {}

local function ensureCore()
    if RP then
        return RP
    end

    RP = _G.RP_CORE
    return RP
end

local function randomAnnouncement()
    local config = AmbientePTConfig and AmbientePTConfig.announcements or {}
    local list = config.messages or {}
    if #list == 0 then
        return nil
    end

    math.randomseed(GetGameTimer())
    local index = math.random(1, #list)
    return list[index]
end

CreateThread(function()
    local config = AmbientePTConfig and AmbientePTConfig.announcements or {}
    local intervalMinutes = config.intervalMinutes or 8
    local interval = intervalMinutes * 60 * 1000

    while true do
        Wait(interval)

        local message = randomAnnouncement()
        if message then
            TriggerClientEvent('ambiente_pt:announce', -1, message)
        end
    end
end)

local function canReward(source, hotspot)
    if not hotspot or not hotspot.id then
        return false, 'Ponto inválido.'
    end

    local key = ('%s:%s'):format(source, hotspot.id)
    local now = os.time()
    local last = cooldowns[key] or 0
    local cooldown = hotspot.cooldownSeconds or 300

    local remaining = (last + cooldown) - now
    if remaining > 0 then
        return false, ('Aguarde %ds para voltar a usar este ponto.'):format(math.ceil(remaining))
    end

    cooldowns[key] = now
    return true
end

RegisterNetEvent('ambiente_pt:claimHotspot', function(id)
    local src = source
    local hotspot

    for _, entry in ipairs(AmbientePTConfig.hotspots or {}) do
        if entry.id == id then
            hotspot = entry
            break
        end
    end

    if not hotspot then
        return
    end

    local ok, reason = canReward(src, hotspot)
    if not ok then
        TriggerClientEvent('rp_core:notify', src, reason, 'warning')
        return
    end

    ensureCore()

    if hotspot.reward and exports['inventory'] and exports['inventory'].AddItem then
        local success, message = exports['inventory']:AddItem(src, hotspot.reward.item, hotspot.reward.count or 1, hotspot.reward.metadata or {})
        if success then
            TriggerClientEvent('rp_core:notify', src, ('Recebeste %dx %s em %s.'):format(hotspot.reward.count or 1, hotspot.reward.item, hotspot.label), 'success')
        else
            TriggerClientEvent('rp_core:notify', src, message or 'Não foi possível entregar o item.', 'error')
        end
    end

    if hotspot.extra and exports['inventory'] and exports['inventory'].AddItem then
        exports['inventory']:AddItem(src, hotspot.extra.item, hotspot.extra.count or 1, hotspot.extra.metadata or {})
    end
end)

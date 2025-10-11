local QBCore = exports['qb-core']:GetCoreObject()

local function getConvar(name)
    local v = GetConvar(name, '')
    return v ~= '' and v or nil
end

local function sendDiscord(title, description, color)
    local webhook = getConvar('discord_webhook_admin') or getConvar('discord_webhook_anticheat')
    if not webhook then return end
    local embed = {{ title = title, description = description, color = color or 3066993, footer = { text = os.date('%d/%m/%Y %H:%M:%S') } }}
    PerformHttpRequest(webhook, function() end, 'POST', json.encode({ embeds = embed }), { ['Content-Type'] = 'application/json' })
end

local function checkResource(res)
    local state = GetResourceState(res)
    return state == 'started', state
end

local critical = {
    'qb-core','oxmysql','qb-inventory','qb-phone','qb-apartments',
    'pt-core','pt-advanced-economy','pt-banking-loans','pt-anticheat','pt-inventory-guard'
}

local function preflight()
    local issues = {}
    -- DB connectivity simple ping
    local ok = pcall(function()
        if MySQL and MySQL.query then MySQL.query('SELECT 1') end
    end)
    if not ok then table.insert(issues, 'DB: falha ao executar SELECT 1') end
    -- Resources
    for _, r in ipairs(critical) do
        local okRes, state = checkResource(r)
        if not okRes then table.insert(issues, ('Recurso %s não iniciado (estado: %s)'):format(r, state)) end
    end
    if #issues > 0 then
        sendDiscord('Preflight: Problemas detectados', table.concat(issues, '\n'), 15158332)
    else
        print('[pt-health-monitor] Preflight OK')
    end
end

local function autoHeal()
    for _, r in ipairs(critical) do
        local okRes, state = checkResource(r)
        if not okRes then
            print(('[pt-health-monitor] Reiniciando %s (estado: %s)'):format(r, state))
            ExecuteCommand('restart '..r)
            sendDiscord('Auto-Heal', ('Recurso reiniciado: %s (estado: %s)'):format(r, state), 15844367)
        end
    end
end

CreateThread(function()
    Wait(5000)
    preflight()
    while true do
        Wait(60000) -- 1min
        autoHeal()
    end
end)

RegisterCommand('healthcheck', function(src)
    if src == 0 then
        preflight()
    end
end)

local QBCore = exports['qb-core']:GetCoreObject()

-- carregar módulo de logs de forma segura (FiveM não usa require padrão para paths)
local logs = (function()
    local base = GetResourcePath(GetCurrentResourceName())
    local fn = base and (base .. '/server/logs.lua') or nil
    local chunk, err = loadfile(fn)
    if not chunk then
        print('[pt-anticheat] Falha ao carregar logs.lua: '..tostring(err))
        return { logToDiscord = function() end }
    end
    local ok, mod = pcall(chunk)
    if not ok then
        print('[pt-anticheat] Erro ao executar logs.lua: '..tostring(mod))
        return { logToDiscord = function() end }
    end
    return mod or { logToDiscord = function() end }
end)()

-- Anti-spam / Rate limiting por jogador e evento
local function getIntConvar(name, def)
    local v = tonumber(GetConvar(name, tostring(def)))
    return v or def
end

local RATE_WINDOW_MS = getIntConvar('anticheat_rate_window_ms', 5000)
local RATE_MAX_EVENTS = getIntConvar('anticheat_rate_max_events', 5)
local _eventHits = {}

-- Rate limit por IP
local IP_RATE_WINDOW_MS = getIntConvar('anticheat_ip_rate_window_ms', 8000)
local IP_RATE_MAX_EVENTS = getIntConvar('anticheat_ip_rate_max_events', 12)
local _ipHits = {}

-- Explosões: thresholds configuráveis
local EXP_DAMAGE_THRESHOLD = tonumber(GetConvar('anticheat_explosion_damage_threshold', '2.0')) or 2.0
local EXP_BLACKLIST = {}
local function parseExplosionBlocklist()
    local list = GetConvar('anticheat_explosion_blocklist', '7,29,34')
    local t = {}
    for id in string.gmatch(list, '%d+') do
        t[tonumber(id)] = true
    end
    EXP_BLACKLIST = t
end
parseExplosionBlocklist()

-- Atualizar convars periodicamente
CreateThread(function()
    while true do
        RATE_WINDOW_MS = getIntConvar('anticheat_rate_window_ms', RATE_WINDOW_MS)
        RATE_MAX_EVENTS = getIntConvar('anticheat_rate_max_events', RATE_MAX_EVENTS)
        IP_RATE_WINDOW_MS = getIntConvar('anticheat_ip_rate_window_ms', IP_RATE_WINDOW_MS)
        IP_RATE_MAX_EVENTS = getIntConvar('anticheat_ip_rate_max_events', IP_RATE_MAX_EVENTS)
        EXP_DAMAGE_THRESHOLD = tonumber(GetConvar('anticheat_explosion_damage_threshold', tostring(EXP_DAMAGE_THRESHOLD))) or EXP_DAMAGE_THRESHOLD
        parseExplosionBlocklist()
        Wait(60000)
    end
end)

local function rateOk(src, key)
    local now = GetGameTimer() or 0
    _eventHits[src] = _eventHits[src] or {}
    local bucket = _eventHits[src][key]
    if not bucket then
        bucket = {count = 0, start = now}
        _eventHits[src][key] = bucket
    end
    if now - bucket.start > RATE_WINDOW_MS then
        bucket.count = 0
        bucket.start = now
    end
    bucket.count = bucket.count + 1
    if bucket.count > RATE_MAX_EVENTS then
        return false
    end
    return true
end

local function isWhitelisted(src)
    if src == 0 then return true end
    if IsPlayerAceAllowed and IsPlayerAceAllowed(src, 'anticheat.bypass') then return true end
    if QBCore and QBCore.Functions and QBCore.Functions.HasPermission and QBCore.Functions.HasPermission(src, 'admin') then return true end
    return false
end

local function getPlayerIP(src)
    local ep = GetPlayerEndpoint and GetPlayerEndpoint(src)
    if ep and ep ~= '' then return ep end
    -- fallback by identifiers
    if GetPlayerIdentifiers then
        for _, id in ipairs(GetPlayerIdentifiers(src)) do
            if id:sub(1,3) == 'ip:' then
                return id:sub(4)
            end
        end
    end
    return nil
end

local function rateOkIP(ip, key)
    if not ip then return true end
    local now = GetGameTimer() or 0
    _ipHits[ip] = _ipHits[ip] or {}
    local bucket = _ipHits[ip][key]
    if not bucket then
        bucket = {count = 0, start = now}
        _ipHits[ip][key] = bucket
    end
    if now - bucket.start > IP_RATE_WINDOW_MS then
        bucket.count = 0
        bucket.start = now
    end
    bucket.count = bucket.count + 1
    if bucket.count > IP_RATE_MAX_EVENTS then
        return false
    end
    return true
end

local function rateGate(src, key)
    if not rateOk(src, key) then return false end
    local ip = getPlayerIP(src)
    if not rateOkIP(ip, key) then return false end
    return true
end

-- Bloquear explosões abusivas (anti-mass grief)
AddEventHandler('explosionEvent', function(sender, ev)
    if isWhitelisted(sender) then return end
    -- Heurísticas: bloquear tipos e magnitudes anormais
    local blk = EXP_BLACKLIST[ev.explosionType] == true
    local dmg = (ev.damageScale and ev.damageScale > EXP_DAMAGE_THRESHOLD)
    if blk or dmg then
        if not rateGate(sender, 'expl:'..tostring(ev.explosionType)) then CancelEvent() return end
        CancelEvent()
        local name = GetPlayerName(sender)
        logs.logToDiscord('AntiCheat: Explosão Bloqueada', (name or 'Desconhecido')..' tentou criar explosão tipo '..tostring(ev.explosionType)..' com escala '..tostring(ev.damageScale), 16711680)
    end
end)

-- Lista negra de eventos e comandos
local BlacklistEvents = {
    'esx:getSharedObject',
    'esx_society:openBossMenu',
    'esx_policejob:handcuff',
    'esx_policejob:drag',
    'esx_policejob:putInVehicle',
    'esx_policejob:OutVehicle',
    'esx:spawnVehicle',
    'esx:deleteVehicle',
    'esx:giveInventoryItem',
    'esx:removeInventoryItem',
    'esx:teleport',
    'esx:setJob',
    'esx:setGroup',
    'esx:addMoney',
    'esx:removeMoney',
    'esx:setAccountMoney',
    'esx:giveWeapon',
    'esx:giveAccountMoney',
    'esx:giveBankMoney',
    'esx:giveCash',
    'esx:giveDirtyMoney',
}

for _, event in ipairs(BlacklistEvents) do
    RegisterNetEvent(event)
    AddEventHandler(event, function()
        local src = source
        local name = GetPlayerName(src)
        if isWhitelisted(src) then return end
        if not rateGate(src, 'bl:'..event) then return end
        DropPlayer(src, 'Tentativa de cheat detectada: '..event)
        logs.logToDiscord('AntiCheat: Evento Bloqueado', (name or 'Desconhecido')..' tentou usar o evento proibido: '..event, 16711680)
    end)
end

-- Deteção de Godmode, Superjump, Speed, etc.
RegisterNetEvent('pt-anticheat:godmode')
AddEventHandler('pt-anticheat:godmode', function()
    local src = source
    local name = GetPlayerName(src)
    if isWhitelisted(src) then return end
    if not rateGate(src, 'godmode') then return end
    DropPlayer(src, 'Godmode detectado')
    logs.logToDiscord('AntiCheat: Godmode', (name or 'Desconhecido')..' foi detetado com godmode.', 16711680)
end)

RegisterNetEvent('pt-anticheat:superjump')
AddEventHandler('pt-anticheat:superjump', function()
    local src = source
    local name = GetPlayerName(src)
    if isWhitelisted(src) then return end
    if not rateGate(src, 'superjump') then return end
    DropPlayer(src, 'Superjump detectado')
    logs.logToDiscord('AntiCheat: Superjump', (name or 'Desconhecido')..' foi detetado com superjump.', 16711680)
end)

RegisterNetEvent('pt-anticheat:speed')
AddEventHandler('pt-anticheat:speed', function()
    local src = source
    local name = GetPlayerName(src)
    if isWhitelisted(src) then return end
    if not rateGate(src, 'speed') then return end
    DropPlayer(src, 'Speed hack detectado')
    logs.logToDiscord('AntiCheat: Speed Hack', (name or 'Desconhecido')..' foi detetado com speed hack.', 16711680)
end)

-- Noclip detection
RegisterNetEvent('pt-anticheat:noclip')
AddEventHandler('pt-anticheat:noclip', function()
    local src = source
    local name = GetPlayerName(src)
    if isWhitelisted(src) then return end
    if not rateGate(src, 'noclip') then return end
    DropPlayer(src, 'Noclip detectado')
    logs.logToDiscord('AntiCheat: Noclip', (name or 'Desconhecido')..' foi detetado com noclip.', 16711680)
end)

-- Menu injection detection
RegisterNetEvent('pt-anticheat:menuinjection')
AddEventHandler('pt-anticheat:menuinjection', function(menu)
    local src = source
    local name = GetPlayerName(src)
    if isWhitelisted(src) then return end
    if not rateGate(src, 'menu:'..tostring(menu)) then return end
    DropPlayer(src, 'Menu de cheat detectado: '..(menu or 'Desconhecido'))
    logs.logToDiscord('AntiCheat: Menu Injection', (name or 'Desconhecido')..' foi detetado com menu: '..(menu or 'Desconhecido'), 16711680)
end)

-- Monitorização de dinheiro, armas, veículos, etc. pode ser expandida

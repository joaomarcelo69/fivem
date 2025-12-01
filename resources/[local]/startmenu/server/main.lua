local configCache = nil

local function cloneTable(tbl)
    if type(tbl) ~= 'table' then
        return tbl
    end

    local result = {}
    for key, value in pairs(tbl) do
        if type(value) == 'table' then
            result[key] = cloneTable(value)
        else
            result[key] = value
        end
    end

    return result
end

local function mergeTables(base, override)
    if type(base) ~= 'table' or type(override) ~= 'table' then
        return base
    end

    for key, value in pairs(override) do
        if type(value) == 'table' and type(base[key]) == 'table' then
            mergeTables(base[key], value)
        else
            base[key] = cloneTable(value)
        end
    end

    return base
end

local function fetchConfig()
    local defaults = (StartMenuConfig and StartMenuConfig.defaults) or {}
    local cfg = cloneTable(defaults)

    local RP = _G.RP_CORE
    if RP and RP.config and RP.config.UI and RP.config.UI.StartMenu then
        cfg = mergeTables(cfg or {}, RP.config.UI.StartMenu)
    end

    return cfg
end

local function getConfig()
    if not configCache then
        configCache = fetchConfig()
    end

    return configCache
end

AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    configCache = fetchConfig()
end)

AddEventHandler('rp_core:databaseReady', function()
    configCache = nil
end)

RegisterNetEvent('startmenu:requestConfig', function()
    local src = source
    TriggerClientEvent('startmenu:receiveConfig', src, getConfig())
end)

RegisterNetEvent('startmenu:enteredCity', function()
    local src = source
    local name = GetPlayerName(src) or ('ID %d'):format(src)
    print(('^2[startmenu]^7 %s entrou na cidade através do menu inicial.'):format(name))
end)

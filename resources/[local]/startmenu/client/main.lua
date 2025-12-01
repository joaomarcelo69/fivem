local config = nil
local buttonLookup = {}
local isOpen = false
local firstSpawn = true
local pendingReason = nil
local defaultConfig = (StartMenuConfig and StartMenuConfig.defaults) or {}
local reopenKey = defaultConfig.reopenKey or 'F1'
local keyMappingRegistered = false

local function applyFocus(active)
    SetNuiFocus(active, active)
    if SetNuiFocusKeepInput then
        SetNuiFocusKeepInput(false)
    end
end

local function ensureKeyMapping()
    if keyMappingRegistered then
        return
    end

    RegisterCommand('menu_inicial', function()
        if isOpen then
            return
        end
        openMenu('atalho')
    end, false)

    RegisterKeyMapping('menu_inicial', 'Abrir menu inicial do servidor', 'keyboard', reopenKey)
    keyMappingRegistered = true
end

local function closeMenu(playSound)
    if not isOpen then
        return
    end

    if playSound then
        PlaySoundFrontend(-1, 'SELECT', 'HUD_FRONTEND_DEFAULT_SOUNDSET', false)
    end

    isOpen = false
    applyFocus(false)
    SendNUIMessage({ action = 'close' })
end

local function openMenu(reason)
    ensureKeyMapping()

    if isOpen then
        return
    end

    if not config then
        pendingReason = reason or 'manual'
        TriggerServerEvent('startmenu:requestConfig')
        return
    end

    isOpen = true
    applyFocus(true)

    SendNUIMessage({
        action = 'open',
        reason = reason or 'manual',
        config = config
    })
end

local function executeButton(button)
    if not button then
        return
    end

    local action = button.action or 'none'
    if action == 'enter' then
        closeMenu(true)
        TriggerServerEvent('startmenu:enteredCity')
        local key = (config and config.reopenKey) or reopenKey
        TriggerEvent('chat:addMessage', {
            color = { 246, 183, 60 },
            args = { 'Menu Inicial', ('Prima %s para reabrir o menu inicial quando quiser.'):format(key or 'F1') }
        })
    elseif action == 'command' then
        if button.value then
            local command = button.value
            if command:sub(1, 1) == '/' then
                command = command:sub(2)
            end
            ExecuteCommand(command)
        end
        SendNUIMessage({ action = 'toast', message = 'Comando executado.' })
    elseif action == 'event' then
        if button.value then
            TriggerEvent(button.value, button.payload)
        end
    elseif action == 'server_event' then
        if button.value then
            TriggerServerEvent(button.value, button.payload)
        end
    elseif action == 'copy' then
        SendNUIMessage({ action = 'copy', text = button.value or '' })
    end
end

local function applyConfig(data)
    config = data or defaultConfig
    buttonLookup = {}

    if config.buttons then
        for _, entry in ipairs(config.buttons) do
            if entry.id then
                buttonLookup[entry.id] = entry
            end
        end
    end

    if config.reopenKey and config.reopenKey ~= reopenKey and not keyMappingRegistered then
        reopenKey = config.reopenKey
    end

    if pendingReason then
        local reason = pendingReason
        pendingReason = nil
        openMenu(reason)
    end
end

RegisterNetEvent('startmenu:toggle', function(state, reason)
    if state then
        openMenu(reason or 'manual')
    else
        closeMenu(false)
    end
end)

RegisterNetEvent('startmenu:receiveConfig', function(data)
    applyConfig(data)
end)

RegisterNUICallback('button', function(data, cb)
    local id = data and data.id
    local button = buttonLookup[id]

    if not button and id == 'enter' then
        button = { action = 'enter' }
    end

    executeButton(button)
    cb('ok')
end)

RegisterNUICallback('close', function(_, cb)
    closeMenu(false)
    cb('ok')
end)

AddEventHandler('playerSpawned', function()
    if firstSpawn then
        firstSpawn = false
        openMenu('primeiro_acesso')
    end
end)

AddEventHandler('onClientResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    ensureKeyMapping()
    TriggerServerEvent('startmenu:requestConfig')
end)

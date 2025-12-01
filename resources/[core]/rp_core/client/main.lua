local playerData = {}
local colours = {
    success = 25,
    info = 210,
    warning = 194,
    error = 6
}

local indicatorState = {
    left = false,
    right = false,
    hazard = false
}
local indicatorKeys = (RPConfig and RPConfig.Controls and RPConfig.Controls.Indicators) or {}
local indicatorDefaults = {
    left = indicatorKeys.left or 'LEFT',
    right = indicatorKeys.right or 'RIGHT',
    hazard = indicatorKeys.hazard or 'DOWN'
}
local indicatorBindings = {}
local indicatorHintShown = false
local indicatorRegistered = false
local lastIndicatorVehicle = 0

local function showNotification(message, messageType)
    messageType = messageType or 'info'
    local colour = colours[messageType] or colours.info
    SetNotificationBackgroundColor(colour)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(message)
    EndTextCommandThefeedPostTicker(false, true)
end

local function uppercaseKey(key)
    if not key or key == '' then
        return 'N/D'
    end
    return string.upper(key)
end

local function resetIndicators()
    if lastIndicatorVehicle ~= 0 and DoesEntityExist(lastIndicatorVehicle) then
        SetVehicleIndicatorLights(lastIndicatorVehicle, 0, false)
        SetVehicleIndicatorLights(lastIndicatorVehicle, 1, false)
    end

    indicatorState.left = false
    indicatorState.right = false
    indicatorState.hazard = false
    lastIndicatorVehicle = 0
end

local function updateIndicatorLights()
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, false) then
        resetIndicators()
        return
    end

    local vehicle = GetVehiclePedIsIn(ped, false)
    if GetPedInVehicleSeat(vehicle, -1) ~= ped then
        resetIndicators()
        return
    end

    lastIndicatorVehicle = vehicle
    SetVehicleIndicatorLights(vehicle, 0, indicatorState.left or indicatorState.hazard)
    SetVehicleIndicatorLights(vehicle, 1, indicatorState.right or indicatorState.hazard)
end

local function toggleIndicator(side)
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, false) then
        showNotification(_U('indicator_vehicle_required'), 'error')
        resetIndicators()
        return
    end

    local vehicle = GetVehiclePedIsIn(ped, false)
    if GetPedInVehicleSeat(vehicle, -1) ~= ped then
        showNotification(_U('indicator_vehicle_required'), 'error')
        resetIndicators()
        return
    end

    if side == 'hazard' then
        local newState = not indicatorState.hazard
        indicatorState.hazard = newState
        indicatorState.left = false
        indicatorState.right = false
        if newState then
            showNotification(_U('indicator_hazard_on'), 'info')
        else
            showNotification(_U('indicator_off'), 'info')
        end
    elseif side == 'left' then
        local newState = not indicatorState.left
        indicatorState.left = newState
        if newState then
            indicatorState.hazard = false
            showNotification(_U('indicator_left_on'), 'info')
        elseif not indicatorState.right and not indicatorState.hazard then
            showNotification(_U('indicator_off'), 'info')
        end
    elseif side == 'right' then
        local newState = not indicatorState.right
        indicatorState.right = newState
        if newState then
            indicatorState.hazard = false
            showNotification(_U('indicator_right_on'), 'info')
        elseif not indicatorState.left and not indicatorState.hazard then
            showNotification(_U('indicator_off'), 'info')
        end
    end

    updateIndicatorLights()
end

local function registerIndicatorControls()
    if indicatorRegistered then
        return
    end

    indicatorBindings = {
        left = { command = 'pisca_esq', description = 'Pisca esquerdo', default = indicatorDefaults.left },
        right = { command = 'pisca_dir', description = 'Pisca direito', default = indicatorDefaults.right },
        hazard = { command = 'pisca_quatro', description = 'Quatro piscas', default = indicatorDefaults.hazard }
    }

    for side, info in pairs(indicatorBindings) do
        RegisterCommand('+' .. info.command, function()
            toggleIndicator(side)
        end, false)

        RegisterCommand('-' .. info.command, function() end, false)
        RegisterKeyMapping('+' .. info.command, info.description, 'keyboard', info.default)
    end

    indicatorRegistered = true
end

local function showIndicatorHint()
    if indicatorHintShown or not indicatorBindings.left then
        return
    end

    indicatorHintShown = true
    showNotification(
        _U(
            'indicator_hint',
            uppercaseKey(indicatorBindings.left.default),
            uppercaseKey(indicatorBindings.right.default),
            uppercaseKey(indicatorBindings.hazard.default)
        ),
        'info'
    )
end

registerIndicatorControls()

CreateThread(function()
    while true do
        if indicatorState.left or indicatorState.right or indicatorState.hazard then
            local ped = PlayerPedId()
            if IsPedInAnyVehicle(ped, false) and GetPedInVehicleSeat(GetVehiclePedIsIn(ped, false), -1) == ped then
                updateIndicatorLights()
                Wait(400)
            else
                resetIndicators()
                Wait(800)
            end
        else
            Wait(800)
        end
    end
end)

RegisterNetEvent('rp_core:notify', function(message, messageType)
    showNotification(message, messageType)
end)

RegisterNetEvent('rp_core:initPlayer', function(data)
    playerData = data or {}
    playerData.slot = playerData.slot or (data and data.slot) or 1
    if not indicatorHintShown then
        showIndicatorHint()
    end
end)

RegisterNetEvent('rp_core:moneySync', function(cash, bank)
    if not playerData then
        playerData = {}
    end
    playerData.money = cash
    playerData.bank = bank
    showNotification(('💶 Carteira: %s€ | Conta: %s€'):format(cash, bank), 'info')
end)

RegisterNetEvent('rp_core:jobAssigned', function(jobName, job)
    if not job then return end
    local message = ('📟 Está agora de serviço como %s. Rádio: %s.'):format(job.label, job.radio or 'Livre')
    showNotification(message, 'success')
end)

RegisterNetEvent('rp_core:adminTeleport', function(x, y, z)
    local ped = PlayerPedId()
    RequestCollisionAtCoord(x, y, z)
    SetEntityCoordsNoOffset(ped, x, y, z, false, false, false)
    ClearPedTasksImmediately(ped)
end)

RegisterNetEvent('rp_core:adminHeal', function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    NetworkResurrectLocalPlayer(coords.x, coords.y, coords.z + 0.5, heading, true, false)
    ClearPedBloodDamage(ped)
    SetPedArmour(ped, 100)
    SetEntityHealth(ped, GetEntityMaxHealth(ped))
    ClearPedTasksImmediately(ped)
end)

RegisterNetEvent('rp_core:adminAnnouncement', function(author, message)
    showNotification(_U('admin_announce_format', author, message), 'info')
end)

RegisterNetEvent('rp_core:showIdentity', function(data)
    if not data then return end
    local jobLabel = data.job
    if data.job and RPConfig and RPConfig.Jobs and RPConfig.Jobs[data.job] then
        jobLabel = RPConfig.Jobs[data.job].label
    end

    local text = ('🪪 %s %s | NIF %s | Profissão: %s'):format(data.firstname or 'Sem nome', data.lastname or '', data.citizenId or 'N/D', jobLabel or 'Indefinido')
    showNotification(text, 'info')
end)

AddEventHandler('onClientResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    Wait(500)
    TriggerServerEvent('rp_core:requestData')
end)

exports('GetPlayerData', function()
    return playerData
end)

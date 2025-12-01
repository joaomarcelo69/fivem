local onDuty = {}
local activePatrols = {}

local function getCore()
    return _G.RP_CORE
end

local function ensurePatrolList()
    local list = {}
    if not GNRConfig or not GNRConfig.patrolZones then
        return list
    end

    for key in pairs(GNRConfig.patrolZones) do
        table.insert(list, key)
    end

    table.sort(list)
    return list
end

local function isGNR(source)
    local RP = getCore()
    if not RP then return false end

    local player = RP.players[source]
    return player and player.job == 'gnr'
end

RegisterCommand('gnr_servico', function(source)
    local RP = getCore()
    if not RP then return end

    if not isGNR(source) then
        TriggerClientEvent('rp_core:notify', source, 'Apenas militares GNR podem usar este comando.', 'error')
        return
    end

    onDuty[source] = not onDuty[source]
    activePatrols[source] = nil

    TriggerClientEvent('gnr:setDuty', source, onDuty[source], GNRConfig)

    if onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, _U('gnr_service_on'), 'success')
    else
        TriggerClientEvent('rp_core:notify', source, _U('gnr_service_off'), 'info')
    end
end, false)

RegisterCommand('gnr_patrulha', function(source)
    local RP = getCore()
    if not RP then return end

    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, 'Ative o serviço com /gnr_servico antes de pedir uma patrulha.', 'error')
        return
    end

    local zones = ensurePatrolList()
    if #zones == 0 then
        TriggerClientEvent('rp_core:notify', source, 'Não existem zonas configuradas.', 'error')
        return
    end

    local current = activePatrols[source]
    local nextIndex = 1

    if current then
        for i, zoneId in ipairs(zones) do
            if zoneId == current then
                nextIndex = i + 1
                break
            end
        end
    end

    if nextIndex > #zones then
        nextIndex = 1
    end

    local zoneId = zones[nextIndex]
    activePatrols[source] = zoneId
    TriggerClientEvent('gnr:setPatrol', source, zoneId, GNRConfig.patrolZones[zoneId])
    TriggerClientEvent('rp_core:notify', source, _U('gnr_patrol_assigned', GNRConfig.patrolZones[zoneId].label), 'info')
end, false)

RegisterCommand('gnr_barreira', function(source)
    local RP = getCore()
    if not RP then return end

    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, 'Necessita estar de serviço para colocar barreiras.', 'error')
        return
    end

    TriggerClientEvent('gnr:createRoadblock', source, GNRConfig.roadblockProps or {})
    TriggerClientEvent('rp_core:notify', source, _U('gnr_roadblock_ready'), 'success')
end, false)

RegisterCommand('gnr_reforcos', function(source, args)
    local RP = getCore()
    if not RP then return end

    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, 'Entre de serviço antes de solicitar reforços.', 'error')
        return
    end

    local message = table.concat(args, ' ')
    if message == '' then
        TriggerClientEvent('rp_core:notify', source, 'Descreva a ocorrência após o comando.', 'error')
        return
    end

    local officer = GetPlayerName(source) or 'GNR'
    for _, target in ipairs(RP.getPlayersByJob('gnr')) do
        TriggerClientEvent('gnr:receiveBackup', target, officer, message)
    end
end, false)

AddEventHandler('playerDropped', function()
    onDuty[source] = nil
    activePatrols[source] = nil
end)

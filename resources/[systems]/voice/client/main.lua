local config = VoiceConfig or {}
local ranges = config.ranges or {}
local currentRangeIndex = 1
local hasPma = false

local function formatRangeMessage(range)
    local label = range.label or ('%.1f m'):format(range.distance or 4.0)
    return ('Modo de voz: %s'):format(label)
end

local function waitForVoice()
    if hasPma then
        return
    end

    CreateThread(function()
        while true do
            local state = GetResourceState('pma-voice')
            if state == 'started' then
                hasPma = true
                TriggerEvent('chat:addMessage', {
                    args = { '^5Voz', 'Integração com pma-voice ativa. Use /voz para alternar o alcance.' }
                })
                if ranges[currentRangeIndex] and exports['pma-voice'] then
                    exports['pma-voice']:overrideProximityRange(ranges[currentRangeIndex].distance or 4.0, true)
                end
                break
            elseif state == 'missing' or state == 'unknown' then
                TriggerEvent('chat:addMessage', {
                    args = { '^1Voz', 'Recurso pma-voice não encontrado. Instale-o para ativar rádios e proximidade.' }
                })
                break
            end
            Wait(1000)
        end
    end)
end

RegisterCommand('voz', function()
    if #ranges == 0 then
        TriggerEvent('chat:addMessage', { args = { '^1Voz', 'Configuração de distâncias não definida.' } })
        return
    end

    currentRangeIndex = currentRangeIndex + 1
    if currentRangeIndex > #ranges then
        currentRangeIndex = 1
    end

    if hasPma and exports['pma-voice'] then
        local range = ranges[currentRangeIndex]
        local distance = range.distance or 4.0
        exports['pma-voice']:overrideProximityRange(distance, true)
    end

    TriggerEvent('chat:addMessage', { args = { '^5Voz', formatRangeMessage(ranges[currentRangeIndex]) } })
end, false)

RegisterKeyMapping('voz', 'Alternar modo de voz', 'keyboard', config.toggleKey or 'H')

local function joinRadio(channel, label)
    if not hasPma or not exports['pma-voice'] then
        return
    end

    exports['pma-voice']:setVoiceProperty('radioEnabled', true)
    exports['pma-voice']:setRadioChannel(channel)
    TriggerEvent('chat:addMessage', { args = { '📻 Rádio', ('Sintonizado na frequência %s (%s).'):format(channel, label or 'Serviço') } })
end

local function leaveRadio(message)
    if hasPma and exports['pma-voice'] then
        exports['pma-voice']:removePlayerFromRadio()
    end

    if message then
        TriggerEvent('chat:addMessage', { args = { '📻 Rádio', message } })
    end
end

RegisterNetEvent('rp_voice:applyRadio', function(data)
    if not data then
        leaveRadio('Saiu da rede profissional de rádio.')
        return
    end

    joinRadio(data.channel, data.label)
end)

RegisterNetEvent('rp_voice:clearRadio', function(message)
    leaveRadio(message or 'Ligação de rádio terminada.')
end)

RegisterNetEvent('rp_voice:forceRange', function(index)
    if type(index) ~= 'number' then return end
    if index < 1 or index > #ranges then return end

    currentRangeIndex = index
    if hasPma and exports['pma-voice'] then
        local range = ranges[currentRangeIndex]
        exports['pma-voice']:overrideProximityRange(range.distance or 4.0, true)
    end
    TriggerEvent('chat:addMessage', { args = { '^5Voz', formatRangeMessage(ranges[currentRangeIndex]) } })
end)

AddEventHandler('onClientResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    waitForVoice()
    if ranges[1] then
        TriggerEvent('chat:addMessage', { args = { '^5Voz', formatRangeMessage(ranges[currentRangeIndex]) } })
    end
end)

AddEventHandler('rp_core:jobAssigned', function(jobName)
    TriggerServerEvent('rp_voice:refreshRadio', jobName)
end)

waitForVoice()

local config = VoiceConfig or {}
local RP = nil

local function ensureCore()
    if RP then
        return RP
    end

    RP = _G.RP_CORE
    return RP
end

local function getJobRadio(jobName)
    return config.jobRadios and config.jobRadios[jobName]
end

AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    ensureCore()
end)

AddEventHandler('rp_core:playerJobUpdated', function(source, oldJob, newJob)
    ensureCore()
    local radio = getJobRadio(newJob)
    if radio then
        TriggerClientEvent('rp_voice:applyRadio', source, radio)
    else
        TriggerClientEvent('rp_voice:applyRadio', source, nil)
    end
end)

RegisterNetEvent('rp_voice:refreshRadio', function(jobName)
    local src = source
    ensureCore()

    local player = RP and RP.ensurePlayer and RP.ensurePlayer(src)
    if not player then
        return
    end

    local job = jobName or player.job
    local radio = getJobRadio(job)
    if radio then
        TriggerClientEvent('rp_voice:applyRadio', src, radio)
    else
        TriggerClientEvent('rp_voice:applyRadio', src, nil)
    end
end)

RegisterCommand('radio', function(source, args)
    if source == 0 then
        print('[rp_voice] Comando disponível apenas em jogo.')
        return
    end

    ensureCore()
    local player = RP and RP.ensurePlayer and RP.ensurePlayer(source)
    if not player then
        return
    end

    local desired = args[1]
    if desired and config.jobRadios and config.jobRadios[desired] then
        TriggerClientEvent('rp_voice:applyRadio', source, config.jobRadios[desired])
        TriggerClientEvent('rp_core:notify', source, _U('voice_radio_join', config.jobRadios[desired].label or desired), 'success')
        return
    end

    TriggerClientEvent('rp_voice:applyRadio', source, nil)
    TriggerClientEvent('rp_core:notify', source, _U('voice_radio_leave'), 'info')
end, false)

AddEventHandler('playerDropped', function()
    TriggerClientEvent('rp_voice:applyRadio', source, nil)
end)

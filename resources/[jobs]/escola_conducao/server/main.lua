local Config = DrivingSchoolConfig
local onDuty = {}
local lastNpcStart = {}

local function getCore()
    return _G.RP_CORE
end

local function refreshNpcInstructor()
    local hasOnDuty = false
    for _, state in pairs(onDuty) do
        if state then
            hasOnDuty = true
            break
        end
    end

    local shouldSpawnNpc = not hasOnDuty
    if GlobalState.drivingInstructorNPC ~= shouldSpawnNpc then
        GlobalState.drivingInstructorNPC = shouldSpawnNpc
    end
end

local function clearDuty(source)
    onDuty[source] = nil
    refreshNpcInstructor()
end

AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    GlobalState.drivingInstructorNPC = true
    refreshNpcInstructor()
end)

AddEventHandler('rp_core:playerCreated', function()
    refreshNpcInstructor()
end)

AddEventHandler('rp_core:playerJobUpdated', function(source, previousJob, newJob)
    if previousJob == 'instrutor_conducao' then
        clearDuty(source)
    end

    if newJob ~= 'instrutor_conducao' then
        return
    end

    TriggerClientEvent('drivingschool:jobSynced', source)
    refreshNpcInstructor()
end)

AddEventHandler('playerDropped', function()
    clearDuty(source)
end)

RegisterCommand('instrutor_servico', function(source)
    local RP = getCore()
    if not RP then return end

    local player = RP.players[source]
    if not player or player.job ~= 'instrutor_conducao' then
        TriggerClientEvent('rp_core:notify', source, 'Apenas instrutores credenciados podem usar este comando.', 'error')
        return
    end

    if onDuty[source] then
        onDuty[source] = nil
    else
        onDuty[source] = true
    end

    TriggerClientEvent('drivingschool:setDuty', source, onDuty[source] == true)

    local status = onDuty[source] and 'em serviço' or 'fora de serviço'
    TriggerClientEvent('rp_core:notify', source, ('Está agora %s na escola de condução.'):format(status), 'success')
    refreshNpcInstructor()
end, false)

local function getPracticeRoute()
    local route = {}
    for index, stage in ipairs(Config.practiceRoute or {}) do
        route[index] = {
            coords = stage.coords,
            instruction = stage.instruction,
            radius = stage.radius or Config.stageRadius
        }
    end
    return route
end

local function canUseNpc(source)
    if not GlobalState.drivingInstructorNPC then
        return false, 'Existe um instrutor humano em serviço. Solicite atendimento presencial.'
    end

    local now = os.time()
    if (lastNpcStart[source] or 0) + 120 > now then
        return false, 'Aguarde alguns segundos antes de iniciar outra aula com o instrutor virtual.'
    end

    lastNpcStart[source] = now
    return true
end

RegisterNetEvent('drivingschool:requestNpcLesson', function()
    local src = source
    local allowed, message = canUseNpc(src)
    if not allowed then
        TriggerClientEvent('rp_core:notify', src, message, 'error')
        return
    end

    TriggerClientEvent('drivingschool:startLesson', src, getPracticeRoute(), {
        instructor = 'Instrutor Virtual IMT',
        npc = true
    })
end)

RegisterNetEvent('drivingschool:lessonCompleted', function(context)
    local src = source
    if context and context.instructor then
        TriggerClientEvent('rp_core:notify', src, ('Aula concluída com %s. Solicite a avaliação final na secretaria.'):format(context.instructor), 'success')
    else
        TriggerClientEvent('rp_core:notify', src, 'Aula concluída. Volte à escola para marcar o exame.', 'success')
    end
end)

RegisterCommand('instrutor_aula', function(source, args)
    local RP = getCore()
    if not RP then return end

    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, 'Tem de entrar ao serviço antes de iniciar aulas.', 'error')
        return
    end

    local target = tonumber(args[1] or '')
    if not target or not RP.players[target] then
        TriggerClientEvent('rp_core:notify', source, 'Indique o ID do formando a acompanhar.', 'error')
        return
    end

    TriggerClientEvent('drivingschool:startLesson', target, getPracticeRoute(), {
        instructor = ('Instrutor %s'):format(GetPlayerName(source) or 'IMT'),
        startedBy = source
    })
    TriggerClientEvent('rp_core:notify', source, 'Aula iniciada. Acompanhe o formando pelo rádio.', 'success')
    TriggerClientEvent('rp_core:notify', target, ('O instrutor %s vai acompanhar a sua aula prática.'):format(GetPlayerName(source) or 'IMT'), 'info')
    refreshNpcInstructor()
end, false)

RegisterCommand('instrutor_cancelar', function(source, args)
    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, 'Tem de estar em serviço para cancelar aulas.', 'error')
        return
    end

    local target = tonumber(args[1] or '')
    if not target then
        TriggerClientEvent('rp_core:notify', source, 'Indique o ID do formando a cancelar.', 'error')
        return
    end

    TriggerClientEvent('drivingschool:endLesson', target, 'A aula foi cancelada pelo instrutor.')
    TriggerClientEvent('rp_core:notify', source, 'Aula cancelada e formando notificado.', 'success')
end, false)

RegisterCommand('instrutor_viatura', function(source)
    local RP = getCore()
    if not RP then return end

    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, 'Entre ao serviço antes de requisitar uma viatura de instrução.', 'error')
        return
    end

    TriggerClientEvent('drivingschool:spawnVehicle', source, Config.lessonVehicle)
end, false)

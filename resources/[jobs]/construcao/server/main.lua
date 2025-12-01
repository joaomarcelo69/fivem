local onDuty = {}
local activeProjects = {}
local assignedEquipment = {}

math.randomseed(os.time() + GetHashKey('construcao'))

local function getCore()
    return _G.RP_CORE
end

local function isAuthorised(source)
    local RP = getCore()
    if not RP then return false end

    local player = RP.players[source]
    if not player then return false end

    local allowed = ConstrucaoConfig and ConstrucaoConfig.allowedJobs or {}
    for _, job in ipairs(allowed) do
        if player.job == job then
            return true
        end
    end

    return false
end

local function formatEquipmentList()
    local entries = {}
    for _, equipment in ipairs(ConstrucaoConfig.equipment or {}) do
        table.insert(entries, ('%s (%s)'):format(equipment.id, equipment.label))
    end
    return table.concat(entries, ', ')
end

local function chooseProject()
    local list = ConstrucaoConfig.projects or {}
    local keys = {}
    for id in pairs(list) do
        table.insert(keys, id)
    end

    if #keys == 0 then
        return nil, nil
    end

    local projectId = keys[math.random(1, #keys)]
    return projectId, list[projectId]
end

local function clearState(source)
    onDuty[source] = nil
    activeProjects[source] = nil
    assignedEquipment[source] = nil
    TriggerClientEvent('construcao:cleanupEquipment', source)
    TriggerClientEvent('construcao:completeProject', source, ConstrucaoConfig)
end

RegisterCommand('obra_servico', function(source)
    local RP = getCore()
    if not RP then return end

    if not isAuthorised(source) then
        TriggerClientEvent('rp_core:notify', source, _U('construcao_not_on_job'), 'error')
        return
    end

    onDuty[source] = not onDuty[source]

    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, _U('construcao_duty_off'), 'info')
        clearState(source)
        TriggerClientEvent('construcao:setDuty', source, false, ConstrucaoConfig)
        return
    end

    TriggerClientEvent('rp_core:notify', source, _U('construcao_duty_on'), 'success')
    TriggerClientEvent('construcao:setDuty', source, true, ConstrucaoConfig)
end, false)

RegisterCommand('obra_viatura', function(source, args)
    local RP = getCore()
    if not RP then return end

    if not isAuthorised(source) then
        TriggerClientEvent('rp_core:notify', source, _U('construcao_not_on_job'), 'error')
        return
    end

    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, _U('construcao_stage_locked'), 'warning')
        return
    end

    if not args or not args[1] then
        TriggerClientEvent('rp_core:notify', source, _U('construcao_equipment_list', formatEquipmentList()), 'info')
        return
    end

    local requested = args[1]:lower()
    local equipment

    for _, entry in ipairs(ConstrucaoConfig.equipment or {}) do
        if entry.id:lower() == requested then
            equipment = entry
            break
        end
    end

    if not equipment then
        TriggerClientEvent('rp_core:notify', source, _U('construcao_equipment_invalid', requested), 'error')
        return
    end

    local player = RP.players[source]
    local authorised = false

    for _, job in ipairs(equipment.jobs or {}) do
        if player.job == job then
            authorised = true
            break
        end
    end

    if not authorised then
        TriggerClientEvent('rp_core:notify', source, _U('construcao_equipment_forbidden'), 'error')
        return
    end

    assignedEquipment[source] = equipment
    TriggerClientEvent('construcao:spawnEquipment', source, equipment, ConstrucaoConfig)
end, false)

RegisterNetEvent('construcao:requestProject', function()
    local src = source
    local RP = getCore()
    if not RP then return end

    if not onDuty[src] then
        TriggerClientEvent('rp_core:notify', src, _U('construcao_stage_locked'), 'warning')
        return
    end

    if activeProjects[src] then
        local state = activeProjects[src]
        TriggerClientEvent('construcao:setStage', src, state.stage, state.project, ConstrucaoConfig)
        return
    end

    local projectId, project = chooseProject()
    if not projectId then
        TriggerClientEvent('rp_core:notify', src, _U('construcao_no_projects'), 'warning')
        return
    end

    activeProjects[src] = {
        id = projectId,
        project = project,
        stage = 1,
        bonus = 0
    }

    TriggerClientEvent('construcao:startProject', src, projectId, project, ConstrucaoConfig)
    TriggerClientEvent('rp_core:notify', src, _U('construcao_project_assigned', project.label), 'info')
end)

RegisterNetEvent('construcao:requestProjectStatus', function()
    local src = source
    local state = activeProjects[src]
    if not state then return end

    TriggerClientEvent('construcao:setStage', src, state.stage, state.project, ConstrucaoConfig)
end)

RegisterNetEvent('construcao:completeStage', function(projectId, stageId)
    local src = source
    local RP = getCore()
    if not RP then return end

    local state = activeProjects[src]
    if not state or state.id ~= projectId then
        TriggerClientEvent('rp_core:notify', src, _U('construcao_not_on_job'), 'error')
        return
    end

    local project = state.project
    local steps = project and project.steps or {}
    local current = steps[state.stage]

    if not current or current.id ~= stageId then
        TriggerClientEvent('rp_core:notify', src, _U('construcao_stage_locked'), 'warning')
        return
    end

    state.stage = state.stage + 1
    if current.payoutBonus then
        state.bonus = (state.bonus or 0) + current.payoutBonus
    end

    TriggerClientEvent('rp_core:notify', src, _U('construcao_stage_complete', current.label), 'success')

    if state.stage <= #steps then
        TriggerClientEvent('construcao:setStage', src, state.stage, project, ConstrucaoConfig)
        return
    end

    local totalStages = #steps
    local basePay = project.basePay or 800
    local rewardPerStage = ConstrucaoConfig.rewards and ConstrucaoConfig.rewards.stage or 120
    local completionBonus = ConstrucaoConfig.rewards and ConstrucaoConfig.rewards.completion or 240
    local payout = math.floor(basePay + (totalStages * rewardPerStage) + (state.bonus or 0) + completionBonus)

    if payout > 0 then
        RP.addMoney(src, payout, 'bank', { notify = true })
        if RP.adjustLedger then
            RP.adjustLedger('treasury', math.floor(payout * 0.18))
            RP.adjustLedger('socialSecurity', math.floor(payout * 0.05))
        end
    end

    TriggerClientEvent('rp_core:notify', src, _U('construcao_project_complete', payout), 'success')
    TriggerClientEvent('construcao:completeProject', src, ConstrucaoConfig)
    activeProjects[src] = nil
end)

AddEventHandler('playerDropped', function()
    local src = source
    onDuty[src] = nil
    activeProjects[src] = nil
    assignedEquipment[src] = nil
end)

local onDuty = {}
local activeScenes = {}
local collectedScenes = {}

local function clearCollected(source)
    local prefix = tostring(source) .. ':'
    for key in pairs(collectedScenes) do
        if key:sub(1, #prefix) == prefix then
            collectedScenes[key] = nil
        end
    end
end

local function getCore()
    return _G.RP_CORE
end

local function isPJ(source)
    local RP = getCore()
    if not RP then return false end

    local player = RP.players[source]
    return player and player.job == 'pj'
end

local function availableScenes()
    local list = {}
    for id in pairs(PJConfig.evidenceScenes or {}) do
        table.insert(list, id)
    end
    table.sort(list)
    return list
end

local function assignScene(source)
    local scenes = availableScenes()
    if #scenes == 0 then
        return nil
    end

    local current = activeScenes[source]
    local nextIndex = 1

    if current then
        for i, id in ipairs(scenes) do
            if id == current then
                nextIndex = i + 1
                break
            end
        end
    end

    if nextIndex > #scenes then
        nextIndex = 1
    end

    local sceneId = scenes[nextIndex]
    activeScenes[source] = sceneId
    TriggerClientEvent('pj:setScene', source, sceneId, PJConfig.evidenceScenes[sceneId])
    TriggerClientEvent('rp_core:notify', source, ('Nova cena atribuída: %s.'):format(PJConfig.evidenceScenes[sceneId].label), 'info')
    return sceneId
end

RegisterCommand('pj_servico', function(source)
    local RP = getCore()
    if not RP then return end

    if not isPJ(source) then
        TriggerClientEvent('rp_core:notify', source, 'Apenas inspetores PJ podem usar este comando.', 'error')
        return
    end

    onDuty[source] = not onDuty[source]
    activeScenes[source] = nil

    if not onDuty[source] then
        clearCollected(source)
    end

    TriggerClientEvent('pj:setDuty', source, onDuty[source], PJConfig)

    if onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, _U('pj_service_on'), 'success')
    else
        TriggerClientEvent('rp_core:notify', source, _U('pj_service_off'), 'info')
    end
end, false)

RegisterCommand('pj_briefing', function(source)
    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, 'Entre de serviço para receber casos.', 'error')
        return
    end

    assignScene(source)
end, false)

RegisterCommand('pj_recolher', function(source)
    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, 'Entre de serviço e dirija-se a uma cena ativa.', 'error')
        return
    end

    local sceneId = activeScenes[source]
    local scene = sceneId and PJConfig.evidenceScenes[sceneId]
    if not scene then
        TriggerClientEvent('rp_core:notify', source, 'Solicite um briefing com /pj_briefing.', 'error')
        return
    end

    local ped = GetPlayerPed(source)
    local coords = GetEntityCoords(ped)
    if #(coords - scene.coords) > 5.0 then
        TriggerClientEvent('rp_core:notify', source, 'Precisa de estar no perímetro da cena de crime.', 'error')
        return
    end

    local inventory = exports['inventory']
    local hasKit = false
    if inventory and inventory.HasItem then
        local ok, count = inventory:HasItem(source, 'kit_investigacao_criminal')
        hasKit = ok and (count or 0) > 0
    end

    if not hasKit then
        TriggerClientEvent('rp_core:notify', source, 'Necessita do kit de investigação criminal para recolher provas.', 'error')
        return
    end

    local key = ('%s:%s'):format(source, sceneId)
    if collectedScenes[key] then
        TriggerClientEvent('rp_core:notify', source, 'Esta cena já foi processada por si.', 'warning')
        return
    end

    collectedScenes[key] = true

    local timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ')
    if inventory then
        local ok = inventory:AddItem(source, 'evidencia_embalada', 1, {
            cena = scene.label,
            recolha = timestamp
        })
        if not ok then
            TriggerClientEvent('rp_core:notify', source, 'Inventário cheio — entregue evidências no laboratório antes de recolher mais.', 'error')
            return
        end
    end

    TriggerClientEvent('rp_core:notify', source, _U('pj_evidence_packaged'), 'success')
end, false)

RegisterCommand('pj_laboratorio', function(source)
    if not onDuty[source] then
        TriggerClientEvent('rp_core:notify', source, 'Entre de serviço para validar as provas.', 'error')
        return
    end

    local ped = GetPlayerPed(source)
    local coords = GetEntityCoords(ped)
    if #(coords - PJConfig.analysisLab) > 5.0 then
        TriggerClientEvent('rp_core:notify', source, 'Dirija-se ao laboratório forense para registar as provas.', 'error')
        return
    end

    local inventory = exports['inventory']
    if not inventory then
        return
    end

    local state = inventory:GetInventory(source)
    if not state or not state.items or #state.items == 0 then
        TriggerClientEvent('rp_core:notify', source, 'Não foram encontradas evidências embaladas no inventário.', 'error')
        return
    end

    local removed = 0
    for _, item in ipairs(state.items) do
        if item.name == 'evidencia_embalada' then
            local ok = inventory:RemoveItem(source, item.slot, item.count)
            if ok then
                removed = removed + (item.count or 0)
            end
        end
    end

    if removed > 0 then
        local RP = getCore()
        if RP then
            RP.addMoney(source, 120 * removed, 'bank', { notify = true })
            if RP.adjustLedger then
                RP.adjustLedger('treasury', 30 * removed)
            end
        end
        TriggerClientEvent('rp_core:notify', source, ('Arquivo forense atualizado com %d evidências.' ):format(removed), 'success')
    else
        TriggerClientEvent('rp_core:notify', source, 'Nenhuma evidência embalada para registar.', 'warning')
    end
end, false)

AddEventHandler('playerDropped', function()
    onDuty[source] = nil
    activeScenes[source] = nil
    clearCollected(source)
end)

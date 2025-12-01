local config = ConstrucaoConfig
local onDuty = false
local activeProject = nil
local currentStage = 0
local stageBlip = nil
local dutyVehicle = 0
local currentEquipment = nil
local busy = false
local foremanPed = 0

local function getEquipmentLabel(equipmentId)
    if not equipmentId or not config or not config.equipment then
        return equipmentId
    end

    for _, entry in ipairs(config.equipment) do
        if entry.id == equipmentId then
            return entry.label or equipmentId
        end
    end

    return equipmentId
end

local function ensureConfig(newConfig)
    if newConfig then
        config = newConfig
    end
end

local function removeBlip()
    if stageBlip and DoesBlipExist(stageBlip) then
        RemoveBlip(stageBlip)
    end
    stageBlip = nil
end

local function applyVehicleAppearance(vehicle, info)
    if not info then return end

    if info.colours then
        local primary = info.colours.primary
        local secondary = info.colours.secondary
        if primary and secondary then
            SetVehicleColours(vehicle, primary, secondary)
        end
        if info.colours.pearlescent or info.colours.wheel then
            local currentPearl, currentWheel = GetVehicleExtraColours(vehicle)
            SetVehicleExtraColours(
                vehicle,
                info.colours.pearlescent or currentPearl,
                info.colours.wheel or currentWheel
            )
        end
    end

    if info.livery then
        SetVehicleLivery(vehicle, info.livery)
    end

    if info.extras then
        for extraId, enabled in pairs(info.extras) do
            local idx = tonumber(extraId)
            if idx then
                SetVehicleExtra(vehicle, idx, enabled and 0 or 1)
            end
        end
    end
end

local function spawnEquipmentVehicle(info)
    if not info then return end

    if dutyVehicle ~= 0 and DoesEntityExist(dutyVehicle) then
        DeleteVehicle(dutyVehicle)
        dutyVehicle = 0
    end

    local model = GetHashKey(info.model or 'mixer')
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(0)
    end

    local spawn = info.spawn or vector4(0.0, 0.0, 0.0, 0.0)
    local vehicle = CreateVehicle(model, spawn.x, spawn.y, spawn.z, spawn.w or 0.0, true, false)
    SetVehicleOnGroundProperly(vehicle)
    SetVehicleDirtLevel(vehicle, 0.0)
    SetVehicleNumberPlateText(vehicle, (info.platePrefix or 'OBRA') .. math.random(100, 999))
    SetVehicleFuelLevel(vehicle, 100.0)
    SetVehicleEngineOn(vehicle, true, true, false)
    applyVehicleAppearance(vehicle, info)
    TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
    SetModelAsNoLongerNeeded(model)

    dutyVehicle = vehicle
    currentEquipment = info
end

local function cleanupVehicle()
    if dutyVehicle ~= 0 and DoesEntityExist(dutyVehicle) then
        DeleteVehicle(dutyVehicle)
    end
    dutyVehicle = 0
    currentEquipment = nil
end

local function setStageBlip(coords, label)
    removeBlip()
    if not coords then return end

    stageBlip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(stageBlip, 566)
    SetBlipColour(stageBlip, 47)
    SetBlipScale(stageBlip, 0.85)
    SetBlipAsShortRange(stageBlip, false)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(label or 'Tarefa de construção')
    EndTextCommandSetBlipName(stageBlip)

    SetNewWaypoint(coords.x, coords.y)
end

local function spawnForeman()
    if foremanPed ~= 0 and DoesEntityExist(foremanPed) then
        return
    end

    if not config or not config.npc then return end

    local pedModel = GetHashKey(config.npc.model or 's_m_m_cnstruc_01')
    RequestModel(pedModel)
    while not HasModelLoaded(pedModel) do
        Wait(0)
    end

    local coords = config.npc.coords or vector4(0.0, 0.0, 0.0, 0.0)
    foremanPed = CreatePed(4, pedModel, coords.x, coords.y, coords.z - 1.0, coords.w or 0.0, false, false)
    SetEntityInvincible(foremanPed, true)
    SetBlockingOfNonTemporaryEvents(foremanPed, true)
    FreezeEntityPosition(foremanPed, true)
    TaskStartScenarioInPlace(foremanPed, 'WORLD_HUMAN_CLIPBOARD', 0, true)
    SetModelAsNoLongerNeeded(pedModel)
end

local function deleteForeman()
    if foremanPed ~= 0 and DoesEntityExist(foremanPed) then
        DeletePed(foremanPed)
    end
    foremanPed = 0
end

local function drawMarker(coords)
    DrawMarker(23, coords.x, coords.y, coords.z + 0.15, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.6, 0.6, 0.6, 255, 150, 50, 120, false, true, 2, false, nil, nil, false)
end

local function canDoStage(stage)
    if not stage then return false end

    if stage.requiresVehicle then
        if not currentEquipment or currentEquipment.id ~= stage.requiresVehicle then
            TriggerEvent('rp_core:notify', _U('construcao_equipment_required', getEquipmentLabel(stage.requiresVehicle)), 'warning')
            return false
        end

        if dutyVehicle == 0 or not IsPedInVehicle(PlayerPedId(), dutyVehicle, false) then
            TriggerEvent('rp_core:notify', _U('construcao_enter_vehicle'), 'warning')
            return false
        end
    end

    return true
end

RegisterNetEvent('construcao:setDuty', function(state, newConfig)
    onDuty = state
    ensureConfig(newConfig)

    if onDuty then
        spawnForeman()
    else
        cleanupVehicle()
        removeBlip()
        busy = false
        activeProject = nil
        currentStage = 0
    end
end)

RegisterNetEvent('construcao:startProject', function(projectId, projectData, newConfig)
    ensureConfig(newConfig)

    activeProject = {
        id = projectId,
        data = projectData
    }
    currentStage = 1

    local stage = projectData and projectData.steps and projectData.steps[currentStage]
    if stage then
        setStageBlip(stage.coords, stage.label)
    end
end)

RegisterNetEvent('construcao:setStage', function(index, projectData, newConfig)
    ensureConfig(newConfig)

    if not activeProject then return end

    currentStage = index
    if projectData then
        activeProject.data = projectData
    end

    local stage = activeProject.data and activeProject.data.steps and activeProject.data.steps[currentStage]
    if stage then
        setStageBlip(stage.coords, stage.label)
    else
        removeBlip()
    end
end)

RegisterNetEvent('construcao:completeProject', function(newConfig)
    ensureConfig(newConfig)
    activeProject = nil
    currentStage = 0
    removeBlip()
    busy = false
end)

RegisterNetEvent('construcao:spawnEquipment', function(info, newConfig)
    ensureConfig(newConfig)

    if not onDuty then
        TriggerEvent('rp_core:notify', _U('construcao_not_on_job'), 'error')
        return
    end

    spawnEquipmentVehicle(info)
    TriggerEvent('rp_core:notify', _U('construcao_equipment_assigned', info.label or info.id), 'success')
end)

RegisterNetEvent('construcao:cleanupEquipment', function()
    cleanupVehicle()
end)

AddEventHandler('onClientResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    spawnForeman()
end)

AddEventHandler('onClientResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    cleanupVehicle()
    deleteForeman()
    removeBlip()
end)

Citizen.CreateThread(function()
    spawnForeman()

    while true do
        local sleep = 1000
        if onDuty then
            sleep = 0
            local ped = PlayerPedId()
            local pedCoords = GetEntityCoords(ped)

            if not activeProject then
                local plans = config and config.yard and config.yard.plans
                if plans then
                    drawMarker(plans)
                    local distance = #(pedCoords - plans)
                    if distance < 1.5 and not busy then
                        BeginTextCommandDisplayHelp('STRING')
                        AddTextComponentSubstringPlayerName(_U('construcao_stage_prompt', 'consultar os planos de obra'))
                        EndTextCommandDisplayHelp(0, false, true, 0)

                        if IsControlJustPressed(0, 38) then
                            busy = true
                            TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_CLIPBOARD', 0, true)
                            Wait(3000)
                            ClearPedTasks(ped)
                            TriggerServerEvent('construcao:requestProject')
                            busy = false
                        end
                    end
                end
            else
                local project = activeProject.data
                local stage = project and project.steps and project.steps[currentStage]
                if stage then
                    drawMarker(stage.coords)
                    local distance = #(pedCoords - stage.coords)
                    if distance < 1.5 and not busy then
                        BeginTextCommandDisplayHelp('STRING')
                        AddTextComponentSubstringPlayerName(_U('construcao_stage_prompt', stage.help or stage.label))
                        EndTextCommandDisplayHelp(0, false, true, 0)

                        if IsControlJustPressed(0, 38) then
                            if not canDoStage(stage) then
                                goto continue
                            end

                            busy = true
                            if stage.scenario then
                                TaskStartScenarioInPlace(ped, stage.scenario, 0, true)
                            end

                            local duration = stage.duration or 6000
                            Wait(duration)
                            ClearPedTasks(ped)
                            TriggerServerEvent('construcao:completeStage', activeProject.id, stage.id)
                            busy = false
                        end
                    end
                else
                    TriggerServerEvent('construcao:requestProjectStatus')
                end
            end
        end

        ::continue::
        Wait(sleep)
    end
end)

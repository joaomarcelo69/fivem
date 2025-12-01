local Config = DrivingSchoolConfig
local npcPed
local npcEnabled = false
local routeStages = {}
local currentStage = 0
local currentCoords
local currentRadius = 0.0
local stageBlip
local lessonActive = false
local activeContext = {}
local onDuty = false

local function vectorFromTable(tbl)
    if not tbl then
        return vector3(0.0, 0.0, 0.0)
    end

    return vector3((tbl.x or 0.0) + 0.0, (tbl.y or 0.0) + 0.0, (tbl.z or 0.0) + 0.0)
end

local function loadModel(model)
    local hash = GetHashKey(model)
    if not HasModelLoaded(hash) then
        RequestModel(hash)
        while not HasModelLoaded(hash) do
            Wait(0)
        end
    end
    return hash
end

local function spawnNpc()
    if not npcEnabled then
        return
    end

    if npcPed and DoesEntityExist(npcPed) then
        return
    end

    local spawn = Config.npc.spawn
    if not spawn then
        return
    end

    local modelHash = loadModel(Config.npc.model or 's_m_y_busboy_01')
    npcPed = CreatePed(4, modelHash, spawn.x, spawn.y, spawn.z, spawn.heading or 0.0, false, true)
    SetEntityHeading(npcPed, spawn.heading or 0.0)
    SetEntityInvincible(npcPed, true)
    FreezeEntityPosition(npcPed, true)
    SetBlockingOfNonTemporaryEvents(npcPed, true)
    SetPedFleeAttributes(npcPed, 0, false)
    SetModelAsNoLongerNeeded(modelHash)
end

local function despawnNpc()
    if npcPed and DoesEntityExist(npcPed) then
        DeletePed(npcPed)
    end
    npcPed = nil
end

local function updateNpcState()
    if npcEnabled then
        spawnNpc()
    else
        despawnNpc()
    end
end

local function drawText3D(x, y, z, text)
    local onScreen, screenX, screenY = World3dToScreen2d(x, y, z)
    if not onScreen then
        return
    end

    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextCentre(true)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry('STRING')
    AddTextComponentString(text)
    DrawText(screenX, screenY)

    local factor = (string.len(text) / 280)
    DrawRect(screenX, screenY + 0.0125, 0.018 + factor, 0.035, 0, 0, 0, 140)
end

local function finishLesson(message, messageType)
    if stageBlip and DoesBlipExist(stageBlip) then
        RemoveBlip(stageBlip)
    end
    stageBlip = nil
    routeStages = {}
    currentStage = 0
    currentCoords = nil
    currentRadius = 0.0
    lessonActive = false
    activeContext = {}

    if message then
        TriggerEvent('rp_core:notify', message, messageType or 'info')
    end
end

local function setStage(index)
    if stageBlip and DoesBlipExist(stageBlip) then
        RemoveBlip(stageBlip)
    end

    currentStage = index
    if currentStage > #routeStages then
        TriggerServerEvent('drivingschool:lessonCompleted', activeContext)
        finishLesson('Terminou a aula prática. Regresse à escola para a avaliação.', 'success')
        return
    end

    local stage = routeStages[currentStage]
    if not stage or not stage.coords then
        finishLesson('Percurso inválido configurado na escola de condução.', 'error')
        return
    end
    currentCoords = vectorFromTable(stage.coords)
    currentRadius = stage.radius or Config.stageRadius or 10.0

    stageBlip = AddBlipForCoord(currentCoords.x, currentCoords.y, currentCoords.z)
    SetBlipSprite(stageBlip, Config.waypointSprite or 1)
    SetBlipColour(stageBlip, Config.waypointColour or 46)
    SetBlipRoute(stageBlip, true)
    SetBlipRouteColour(stageBlip, Config.waypointColour or 46)

    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString('Percurso IMT')
    EndTextCommandSetBlipName(stageBlip)

    TriggerEvent('rp_core:notify', stage.instruction or 'Siga para o próximo ponto do percurso.', 'info')
end

local function startLesson(route, context)
    if type(route) ~= 'table' or #route == 0 then
        TriggerEvent('rp_core:notify', 'Não foi possível iniciar a aula: rota inválida.', 'error')
        return
    end

    if lessonActive then
        finishLesson()
    end

    routeStages = route
    lessonActive = true
    activeContext = context or {}

    local instructor = activeContext.instructor or 'Instrutor IMT'
    TriggerEvent('rp_core:notify', ('%s deu início à sua aula prática.'):format(instructor), 'info')
    setStage(1)
end

CreateThread(function()
    npcEnabled = GlobalState.drivingInstructorNPC or false
    updateNpcState()

    while true do
        Wait(1000)
        if npcEnabled and (not npcPed or not DoesEntityExist(npcPed)) then
            spawnNpc()
        end
    end
end)

AddStateBagChangeHandler('drivingInstructorNPC', nil, function(_bagName, _key, value)
    npcEnabled = value
    updateNpcState()
end)

CreateThread(function()
    while true do
        Wait(0)

        if npcEnabled and npcPed and DoesEntityExist(npcPed) then
            local coords = GetEntityCoords(PlayerPedId())
            local interaction = Config.npc.interaction
            if interaction then
                local interactionCoords = vectorFromTable(interaction)
                if #(coords - interactionCoords) <= (Config.npc.interactionRange or 2.0) then
                    drawText3D(interactionCoords.x, interactionCoords.y, interactionCoords.z + 1.0, Config.npc.prompt or 'Pressione ~INPUT_CONTEXT~ para falar com o instrutor virtual')
                    if IsControlJustReleased(0, 38) then
                        TriggerServerEvent('drivingschool:requestNpcLesson')
                    end
                end
            end
        end

        if lessonActive and currentCoords then
            DrawMarker(1, currentCoords.x, currentCoords.y, currentCoords.z - 1.2, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 3.0, 3.0, 1.5, 8, 143, 57, 160, false, false, 2, nil, nil, false)
        end
    end
end)

CreateThread(function()
    while true do
        Wait(400)

        if lessonActive and currentCoords then
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            if #(coords - currentCoords) <= currentRadius then
                setStage(currentStage + 1)
            end
        end
    end
end)

RegisterNetEvent('drivingschool:startLesson', function(route, context)
    startLesson(route, context)
end)

RegisterNetEvent('drivingschool:endLesson', function(message)
    finishLesson(message or 'A aula foi terminada.', 'warning')
end)

RegisterNetEvent('drivingschool:setDuty', function(state)
    onDuty = state
end)

RegisterNetEvent('drivingschool:jobSynced', function()
    onDuty = false
end)

RegisterNetEvent('drivingschool:spawnVehicle', function(vehicleData)
    if type(vehicleData) ~= 'table' then
        TriggerEvent('rp_core:notify', 'Configuração da viatura inválida.', 'error')
        return
    end

    local model = vehicleData.model or 'blista'
    local spawn = vehicleData.spawn or {}
    if not spawn.x or not spawn.y or not spawn.z then
        TriggerEvent('rp_core:notify', 'Ponto de spawn não definido.', 'error')
        return
    end

    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then
        TriggerEvent('rp_core:notify', 'Saia do veículo atual antes de requisitar outro.', 'error')
        return
    end

    local hash = loadModel(model)
    local vehicle = CreateVehicle(hash, spawn.x, spawn.y, spawn.z, spawn.heading or 0.0, true, false)
    SetVehicleOnGroundProperly(vehicle)
    SetModelAsNoLongerNeeded(hash)

    if vehicleData.platePrefix then
        local plate = string.format('%s%03d', vehicleData.platePrefix, math.random(100, 999))
        SetVehicleNumberPlateText(vehicle, plate)
    end

    TaskWarpPedIntoVehicle(ped, vehicle, -1)
    TriggerEvent('rp_core:notify', 'Viatura de instrução pronta. Conduza com responsabilidade.', 'success')
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    despawnNpc()
    finishLesson()
end)

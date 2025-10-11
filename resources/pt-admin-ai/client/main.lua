local QBCore = exports['qb-core']:GetCoreObject()

-- Sistema Cliente de IA Administrativo
local AdminAIClient = {}
AdminAIClient.LastPosition = nil
AdminAIClient.StuckTimer = 0
AdminAIClient.InterfaceOpen = false

-- Inicializar sistema cliente
CreateThread(function()
    print("🤖 Cliente ARIA iniciado!")
    
    -- Monitorização de posição para detecção de stuck
    CreateThread(function()
        while true do
            Wait(5000) -- Verificar a cada 5 segundos
            AdminAIClient.CheckStuckStatus()
        end
    end)
    
    -- Monitorização de performance
    CreateThread(function()
        while true do
            Wait(60000) -- Verificar a cada minuto
            AdminAIClient.ReportPerformance()
        end
    end)
end)

-- Verificar se jogador está preso
function AdminAIClient.CheckStuckStatus()
    local playerPed = PlayerPedId()
    local currentPos = GetEntityCoords(playerPed)
    
    if AdminAIClient.LastPosition then
        local distance = #(currentPos - AdminAIClient.LastPosition)
        
        if distance < 1.0 and not IsPedInAnyVehicle(playerPed, false) then
            AdminAIClient.StuckTimer = AdminAIClient.StuckTimer + 5
            
            -- Se preso por mais de 2 minutos, reportar automaticamente
            if AdminAIClient.StuckTimer >= 120 then
                TriggerServerEvent('pt-admin-ai:playerReportedStuck', currentPos, AdminAIClient.StuckTimer)
                AdminAIClient.StuckTimer = 0 -- Reset para evitar spam
            end
        else
            AdminAIClient.StuckTimer = 0
        end
    end
    
    AdminAIClient.LastPosition = currentPos
end

-- Reportar performance
function AdminAIClient.ReportPerformance()
    local fps = GetFrameTime()
    local ping = GetPlayerPing(PlayerId())
    local entities = GetGamePool('CObject')
    
    TriggerServerEvent('pt-admin-ai:performanceReport', 1000 / fps, ping, #entities)
end

-- Comandos para ativar IA
RegisterCommand('aria', function(source, args, rawCommand)
    local message = table.concat(args, " ")
    if message == "" then
        message = "Preciso de ajuda"
    end
    
    AdminAIClient.RequestHelp(message, "command")
end, false)

RegisterCommand('ajuda', function(source, args, rawCommand)
    local message = table.concat(args, " ")
    if message == "" then
        message = "Preciso de assistência"
    end
    
    AdminAIClient.RequestHelp(message, "help")
end, false)

RegisterCommand('suporte', function(source, args, rawCommand)
    local message = table.concat(args, " ")
    if message == "" then
        message = "Problema técnico"
    end
    
    AdminAIClient.RequestHelp(message, "support")
end, false)

RegisterCommand('bug', function(source, args, rawCommand)
    local message = table.concat(args, " ")
    if message == "" then
        message = "Encontrei um bug"
    end
    
    AdminAIClient.RequestHelp(message, "bug")
end, false)

RegisterCommand('stuck', function(source, args, rawCommand)
    AdminAIClient.RequestHelp("Estou preso e não consigo mover-me", "stuck")
end, false)

-- Função principal para pedir ajuda
function AdminAIClient.RequestHelp(message, requestType)
    if AdminAIClient.InterfaceOpen then
        QBCore.Functions.Notify("🤖 ARIA: Já tem uma sessão de suporte ativa!", "error")
        return
    end
    
    -- Mostrar notificação de processamento
    QBCore.Functions.Notify("🤖 ARIA: A processar o seu pedido...", "primary", 3000)
    
    -- Enviar para servidor
    TriggerServerEvent('pt-admin-ai:requestHelp', message, requestType)
end

-- Receber resposta da IA
RegisterNetEvent('pt-admin-ai:showResponse', function(response)
    AdminAIClient.ShowAIResponse(response)
end)

-- Mostrar resposta da IA
function AdminAIClient.ShowAIResponse(response)
    AdminAIClient.InterfaceOpen = true
    
    -- Abrir interface
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "showResponse",
        response = response
    })
    
    -- Auto-fechar após 15 segundos se não for crítico
    if response.type ~= "escalation" then
        SetTimeout(15000, function()
            AdminAIClient.CloseInterface()
        end)
    end
end

-- Fechar interface
function AdminAIClient.CloseInterface()
    AdminAIClient.InterfaceOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({
        action = "closeInterface"
    })
end

-- Eventos de resolução automática
RegisterNetEvent('pt-admin-ai:checkStuckStatus', function()
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    
    if vehicle == 0 and AdminAIClient.StuckTimer > 60 then
        -- Confirmado como preso
        TriggerServerEvent('pt-admin-ai:confirmStuck', true)
    else
        TriggerServerEvent('pt-admin-ai:confirmStuck', false)
    end
end)

RegisterNetEvent('pt-admin-ai:teleportToSafety', function(coords)
    local playerPed = PlayerPedId()
    
    -- Fade out
    DoScreenFadeOut(1000)
    Wait(1000)
    
    -- Teleportar
    SetEntityCoords(playerPed, coords.x, coords.y, coords.z, false, false, false, true)
    SetEntityHeading(playerPed, 0.0)
    
    -- Fade in
    Wait(500)
    DoScreenFadeIn(1000)
    
    QBCore.Functions.Notify("🤖 ARIA: Foi movido para um local seguro!", "success", 5000)
    AdminAIClient.StuckTimer = 0
end)

RegisterNetEvent('pt-admin-ai:checkVehicleStatus', function()
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    
    local vehicleData = {
        in_vehicle = vehicle ~= 0,
        vehicle_exists = DoesEntityExist(vehicle),
        vehicle_engine = vehicle ~= 0 and GetIsVehicleEngineRunning(vehicle) or false
    }
    
    TriggerServerEvent('pt-admin-ai:vehicleStatusReport', vehicleData)
end)

RegisterNetEvent('pt-admin-ai:respawnLastVehicle', function()
    -- Tentar spawnar último veículo conhecido
    TriggerEvent('qb-garages:client:SpawnLastVehicle')
    QBCore.Functions.Notify("🤖 ARIA: A tentar recuperar o seu veículo...", "primary", 3000)
end)

RegisterNetEvent('pt-admin-ai:resetJobDuty', function()
    -- Reset do duty status
    TriggerEvent('QBCore:Client:OnJobUpdate')
    QBCore.Functions.Notify("🤖 ARIA: Estado de trabalho reiniciado!", "success", 3000)
end)

RegisterNetEvent('pt-admin-ai:refreshHouseKeys', function()
    -- Refresh das chaves de casa
    TriggerEvent('qb-houses:client:refreshKeys')
    QBCore.Functions.Notify("🤖 ARIA: Sistema de habitação atualizado!", "success", 3000)
end)

-- Eventos de notificação para administradores
RegisterNetEvent('pt-admin-ai:adminNotification', function(notification)
    if QBCore.Functions.HasPermission(source, 'admin') then
        local message = string.format(
            "🤖 ARIA ESCALAÇÃO\n👤 %s (ID: %d)\n🔍 %s\n⚠️ Severidade: %s\n📊 Confiança: %.1f%%\n🎫 Sessão: %s",
            notification.player_name,
            notification.player_id,
            notification.problem_type,
            notification.severity,
            notification.confidence * 100,
            notification.session_id
        )
        
        QBCore.Functions.Notify(message, "error", 10000)
        
        -- Som de alerta
        PlaySoundFrontend(-1, "CHECKPOINT_PERFECT", "HUD_MINI_GAME_SOUNDSET", 1)
    end
end)

-- NUI Callbacks
RegisterNUICallback('closeInterface', function(data, cb)
    AdminAIClient.CloseInterface()
    cb('ok')
end)

RegisterNUICallback('requestAdminHelp', function(data, cb)
    -- Jogador quer escalar para admin humano
    TriggerServerEvent('pt-admin-ai:requestHumanAdmin', data.sessionId, data.reason)
    cb('ok')
end)

RegisterNUICallback('markResolved', function(data, cb)
    -- Jogador confirma que problema foi resolvido
    TriggerServerEvent('pt-admin-ai:markResolved', data.sessionId, true)
    AdminAIClient.CloseInterface()
    cb('ok')
end)

RegisterNUICallback('reportFalsePositive', function(data, cb)
    -- Problema não foi realmente resolvido
    TriggerServerEvent('pt-admin-ai:reportFalsePositive', data.sessionId)
    cb('ok')
end)

-- Função para detectar palavras-chave no chat
AddEventHandler('chatMessage', function(source, name, message)
    local lowerMessage = string.lower(message)
    
    -- Verificar palavras-chave de ativação
    for _, keyword in ipairs(Config.AdminAI.activation.keywords) do
        if string.find(lowerMessage, keyword) then
            -- Sugerir uso da ARIA
            SetTimeout(2000, function()
                QBCore.Functions.Notify("💡 Dica: Use /aria [problema] para assistência automática!", "primary", 8000)
            end)
            break
        end
    end
end)

-- Keybind para acesso rápido (F9)
RegisterKeyMapping('aria-help', 'Chamar Assistente ARIA', 'keyboard', 'F9')
RegisterCommand('aria-help', function()
    AdminAIClient.RequestHelp("Preciso de ajuda", "keybind")
end, false)

-- Monitor de FPS baixo automático
CreateThread(function()
    while true do
        Wait(30000) -- Verificar a cada 30 segundos
        
        local fps = GetFrameTime()
        local currentFPS = 1000 / fps
        
        if currentFPS < 20 then
            -- FPS muito baixo - sugerir ajuda
            QBCore.Functions.Notify("⚠️ FPS baixo detectado. Use /aria fps para assistência!", "error", 5000)
        end
    end
end)
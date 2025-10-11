local QBCore = exports['qb-core']:GetCoreObject()

-- Sistema Principal de IA Administrativo
local AdminAI = {}
AdminAI.ActiveSessions = {}
AdminAI.LearningData = {}
AdminAI.Statistics = {
    total_interactions = 0,
    problems_resolved = 0,
    escalations = 0,
    false_positives = 0
}

-- Inicializar sistema
CreateThread(function()
    print("🤖 ARIA - Assistente de IA Administrativo Português iniciado!")
    AdminAI.LoadLearningData()
    AdminAI.StartMonitoring()
    
    -- Sistema de limpeza automática (executa a cada 6 horas)
    CreateThread(function()
        while true do
            Wait(21600000) -- 6 horas
            AdminAI.CleanupOldData()
        end
    end)
end)

-- Carregar dados de aprendizagem
function AdminAI.LoadLearningData()
    local result = MySQL.query.await('SELECT * FROM pt_admin_ai_learning ORDER BY created_at DESC LIMIT 1000')
    if result then
        for _, row in ipairs(result) do
            local data = json.decode(row.learning_data)
            AdminAI.LearningData[row.problem_type] = data
        end
    end
    print("🧠 " .. (#result or 0) .. " padrões de aprendizagem carregados!")
end

-- Processar pedido de ajuda
function AdminAI.ProcessHelpRequest(playerId, message, requestType)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    
    -- Verificar limites
    if not AdminAI.CheckLimits(citizenid) then
        TriggerClientEvent('QBCore:Notify', playerId, 
            "🤖 ARIA: Já utilizou muitas vezes o suporte hoje. Tente novamente mais tarde.", 
            "error", 8000)
        return
    end
    
    -- Criar sessão
    local sessionId = AdminAI.CreateSession(playerId, message, requestType)
    
    -- Analisar problema
    local analysis = AdminAI.AnalyzeProblem(message, requestType, Player)
    
    -- Responder com delay natural
    local responseDelay = math.random(Config.AdminAI.activation.response_delay[1], Config.AdminAI.activation.response_delay[2])
    
    SetTimeout(responseDelay * 1000, function()
        AdminAI.GenerateResponse(playerId, analysis, sessionId)
    end)
    
    AdminAI.Statistics.total_interactions = AdminAI.Statistics.total_interactions + 1
    
    return sessionId
end

-- Criar sessão de suporte
function AdminAI.CreateSession(playerId, message, requestType)
    local Player = QBCore.Functions.GetPlayer(playerId)
    local sessionId = "ARIA_" .. os.time() .. "_" .. playerId
    
    AdminAI.ActiveSessions[sessionId] = {
        player_id = playerId,
        citizenid = Player.PlayerData.citizenid,
        message = message,
        request_type = requestType,
        created_at = os.time(),
        status = "analyzing",
        attempts = 0,
        resolved = false
    }
    
    -- Salvar na base de dados
    MySQL.insert('INSERT INTO pt_admin_ai_sessions (session_id, citizenid, request_data, created_at) VALUES (?, ?, ?, ?)', {
        sessionId,
        Player.PlayerData.citizenid,
        json.encode(AdminAI.ActiveSessions[sessionId]),
        os.date('%Y-%m-%d %H:%M:%S')
    })
    
    return sessionId
end

-- Analisar problema usando IA
function AdminAI.AnalyzeProblem(message, requestType, Player)
    local analysis = {
        problem_type = "unknown",
        severity = "low",
        confidence = 0.0,
        suggested_solutions = {},
        auto_resolvable = false,
        requires_escalation = false
    }
    
    local lowerMessage = string.lower(message)
    
    -- Detecção de padrões de problemas comuns
    local patterns = {
        stuck = {"preso", "stuck", "travado", "não consigo sair", "encravado"},
        vehicle = {"carro", "veiculo", "veículo", "mota", "truck", "desapareceu", "spawnar"},
        inventory = {"inventário", "inventario", "item", "items", "bag", "mochila"},
        money = {"dinheiro", "money", "euros", "saldo", "bank", "banco"},
        job = {"trabalho", "job", "emprego", "duty", "serviço"},
        housing = {"casa", "house", "apartamento", "chave", "porta"},
        phone = {"telefone", "phone", "telemóvel", "telemovel"},
        spawn = {"spawn", "nascer", "aparecer", "respawn"}
    }
    
    -- Calcular correspondências
    local matches = {}
    for category, keywords in pairs(patterns) do
        local score = 0
        for _, keyword in ipairs(keywords) do
            if string.find(lowerMessage, keyword) then
                score = score + 1
            end
        end
        if score > 0 then
            matches[category] = score / #keywords
        end
    end
    
    -- Determinar tipo de problema principal
    local bestMatch = 0
    for category, score in pairs(matches) do
        if score > bestMatch then
            bestMatch = score
            analysis.problem_type = category
            analysis.confidence = score
        end
    end
    
    -- Configurar soluções baseadas no tipo
    if analysis.problem_type ~= "unknown" then
        analysis = AdminAI.ConfigureSolutions(analysis, Player)
    end
    
    -- Usar dados de aprendizagem para melhorar análise
    if AdminAI.LearningData[analysis.problem_type] then
        local learningData = AdminAI.LearningData[analysis.problem_type]
        analysis.confidence = math.min(1.0, analysis.confidence + (learningData.success_rate or 0.1))
    end
    
    return analysis
end

-- Configurar soluções baseadas no tipo de problema
function AdminAI.ConfigureSolutions(analysis, Player)
    local solutions = Config.AdminAI.knowledge_base.common_issues[analysis.problem_type]
    
    if solutions then
        analysis.suggested_solutions = solutions.solutions
        analysis.auto_resolvable = solutions.auto_fix and analysis.confidence > Config.AdminAI.ai_settings.confidence_threshold
        
        -- Determinar severidade
        if analysis.problem_type == "stuck" or analysis.problem_type == "spawn" then
            analysis.severity = "medium"
        elseif analysis.problem_type == "money" and Player.PlayerData.money.bank > 100000 then
            analysis.severity = "high" -- Possível exploit
        else
            analysis.severity = "low"
        end
    end
    
    -- Verificar se requer escalação
    if analysis.severity == "high" or analysis.severity == "critical" or analysis.confidence < Config.AdminAI.ai_settings.escalation_threshold then
        analysis.requires_escalation = true
    end
    
    return analysis
end

-- Gerar resposta da IA
function AdminAI.GenerateResponse(playerId, analysis, sessionId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return end
    
    local session = AdminAI.ActiveSessions[sessionId]
    if not session then return end
    
    -- Escolher saudação aleatória
    local greetings = Config.AdminAI.knowledge_base.portuguese_responses.greetings
    local greeting = greetings[math.random(#greetings)]
    
    -- Resposta inicial
    TriggerClientEvent('pt-admin-ai:showResponse', playerId, {
        type = "greeting",
        message = greeting,
        analysis = analysis
    })
    
    Wait(2000) -- Pausa dramática
    
    if analysis.auto_resolvable and analysis.confidence > Config.AdminAI.ai_settings.confidence_threshold then
        -- Tentar resolver automaticamente
        AdminAI.AttemptAutoResolve(playerId, analysis, sessionId)
    elseif analysis.requires_escalation then
        -- Escalar para administrador humano
        AdminAI.EscalateToAdmin(playerId, analysis, sessionId)
    else
        -- Fornecer informações e sugestões
        AdminAI.ProvideInformation(playerId, analysis, sessionId)
    end
end

-- Tentar resolução automática
function AdminAI.AttemptAutoResolve(playerId, analysis, sessionId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return end
    
    local session = AdminAI.ActiveSessions[sessionId]
    session.status = "resolving"
    session.attempts = session.attempts + 1
    
    -- Mensagem de reconhecimento
    local acknowledgments = Config.AdminAI.knowledge_base.portuguese_responses.acknowledgments
    local ack = acknowledgments[math.random(#acknowledgments)]
    
    TriggerClientEvent('pt-admin-ai:showResponse', playerId, {
        type = "working",
        message = ack .. " A resolver automaticamente..."
    })
    
    Wait(3000) -- Simular tempo de processamento
    
    local success = false
    
    -- Executar soluções baseadas no tipo
    if analysis.problem_type == "stuck" then
        success = AdminAI.ResolvePlyerStuck(playerId)
    elseif analysis.problem_type == "vehicle" then
        success = AdminAI.ResolveVehicleIssue(playerId)
    elseif analysis.problem_type == "inventory" then
        success = AdminAI.ResolveInventoryIssue(playerId)
    elseif analysis.problem_type == "money" then
        success = AdminAI.ResolveMoneyDisplay(playerId)
    elseif analysis.problem_type == "job" then
        success = AdminAI.ResolveJobIssue(playerId)
    elseif analysis.problem_type == "housing" then
        success = AdminAI.ResolveHousingIssue(playerId)
    elseif analysis.problem_type == "phone" then
        success = AdminAI.ResolvePhoneIssue(playerId)
    end
    
    if success then
        -- Sucesso na resolução
        session.status = "resolved"
        session.resolved = true
        AdminAI.Statistics.problems_resolved = AdminAI.Statistics.problems_resolved + 1
        
        local solutions = Config.AdminAI.knowledge_base.portuguese_responses.solutions
        local solution = solutions[math.random(#solutions)]
        
        TriggerClientEvent('pt-admin-ai:showResponse', playerId, {
            type = "success",
            message = solution,
            auto_resolved = true
        })
        
        -- Aprender com o sucesso
        AdminAI.LearnFromSuccess(analysis.problem_type, analysis.suggested_solutions)
        
    else
        -- Falhou - escalar
        AdminAI.EscalateToAdmin(playerId, analysis, sessionId)
    end
    
    -- Atualizar sessão na base de dados
    MySQL.update('UPDATE pt_admin_ai_sessions SET request_data = ?, status = ? WHERE session_id = ?', {
        json.encode(session),
        session.status,
        sessionId
    })
end

-- Resolver jogador preso
function AdminAI.ResolvePlyerStuck(playerId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    -- Verificar se realmente está preso (velocidade 0 por muito tempo)
    TriggerClientEvent('pt-admin-ai:checkStuckStatus', playerId)
    
    Wait(2000)
    
    -- Teleportar para localização segura
    local safeLocations = {
        vector3(-1037.87, -2737.95, 20.17), -- Aeroporto
        vector3(236.22, 217.84, 106.29),    -- Banco Central
        vector3(-265.82, -957.03, 31.22),   -- Hospital
        vector3(425.13, -979.55, 30.71)     // Esquadra
    }
    
    local randomLocation = safeLocations[math.random(#safeLocations)]
    
    TriggerClientEvent('pt-admin-ai:teleportToSafety', playerId, randomLocation)
    
    -- Log da ação
    AdminAI.LogAction(Player.PlayerData.citizenid, "unstuck", "Jogador destravado automaticamente")
    
    return true
end

-- Resolver problemas de veículo
function AdminAI.ResolveVehicleIssue(playerId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    -- Verificar veículos do jogador
    TriggerClientEvent('pt-admin-ai:checkVehicleStatus', playerId)
    
    -- Respawnar último veículo usado (se existir)
    TriggerClientEvent('pt-admin-ai:respawnLastVehicle', playerId)
    
    AdminAI.LogAction(Player.PlayerData.citizenid, "vehicle_fix", "Problema de veículo resolvido")
    
    return true
end

-- Resolver problemas de inventário
function AdminAI.ResolveInventoryIssue(playerId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    -- Forçar refresh do inventário
    TriggerClientEvent('inventory:client:refreshInventory', playerId)
    TriggerClientEvent('QBCore:Player:SetPlayerData', playerId, Player.PlayerData)
    
    AdminAI.LogAction(Player.PlayerData.citizenid, "inventory_refresh", "Inventário sincronizado")
    
    return true
end

-- Resolver problemas de display de dinheiro
function AdminAI.ResolveMoneyDisplay(playerId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    -- Verificar integridade dos dados monetários
    local playerMoney = Player.PlayerData.money
    
    -- Forçar update do HUD
    TriggerClientEvent('hud:client:updateMoney', playerId, playerMoney)
    TriggerClientEvent('QBCore:Player:SetPlayerData', playerId, Player.PlayerData)
    
    AdminAI.LogAction(Player.PlayerData.citizenid, "money_refresh", "Display de dinheiro corrigido")
    
    return true
end

-- Resolver problemas de trabalho
function AdminAI.ResolveJobIssue(playerId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    -- Reset do estado de trabalho
    TriggerClientEvent('QBCore:Client:OnJobUpdate', playerId, Player.PlayerData.job)
    TriggerClientEvent('pt-admin-ai:resetJobDuty', playerId)
    
    AdminAI.LogAction(Player.PlayerData.citizenid, "job_reset", "Estado de trabalho reiniciado")
    
    return true
end

-- Resolver problemas de habitação
function AdminAI.ResolveHousingIssue(playerId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    -- Refresh das chaves de casa
    TriggerClientEvent('pt-admin-ai:refreshHouseKeys', playerId)
    
    AdminAI.LogAction(Player.PlayerData.citizenid, "housing_refresh", "Sistema de habitação reiniciado")
    
    return true
end

-- Resolver problemas de telemóvel
function AdminAI.ResolvePhoneIssue(playerId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    -- Restart do sistema de telemóvel
    TriggerClientEvent('qb-phone:client:restart', playerId)
    
    AdminAI.LogAction(Player.PlayerData.citizenid, "phone_restart", "Telemóvel reiniciado")
    
    return true
end

-- Escalar para administrador humano
function AdminAI.EscalateToAdmin(playerId, analysis, sessionId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return end

    local session = AdminAI.ActiveSessions[sessionId]
    session.status = "escalated"
    AdminAI.Statistics.escalations = AdminAI.Statistics.escalations + 1

    -- Verificar se há staff/admins online
    local staffOnline = false
    local adminGroups = Config.AdminAI.notifications.admin_groups
    local players = QBCore.Functions.GetQBPlayers()
    for adminId, AdminPlayer in pairs(players) do
        local playerGroup = QBCore.Functions.GetPermission(adminId)
        for _, group in ipairs(adminGroups) do
            if playerGroup == group then
                staffOnline = true
                break
            end
        end
        if staffOnline then break end
    end

    if staffOnline then
        -- Mensagem ao jogador
        local escalations = Config.AdminAI.knowledge_base.portuguese_responses.escalations
        local escalation = escalations[math.random(#escalations)]
        TriggerClientEvent('pt-admin-ai:showResponse', playerId, {
            type = "escalation",
            message = escalation,
            ticket_id = sessionId
        })
        -- Notificar administradores
        AdminAI.NotifyAdmins(playerId, analysis, sessionId)
        -- Log da escalação
        AdminAI.LogAction(Player.PlayerData.citizenid, "escalated", "Problema escalado para administrador humano")
    else
        -- Nenhum staff/admin online: fallback IA/NPC
        TriggerClientEvent('pt-admin-ai:showResponse', playerId, {
            type = "escalation",
            message = "Nenhum staff/admin está disponível neste momento. A ARIA (IA) irá tentar resolver o seu problema automaticamente!",
            ticket_id = sessionId
        })
        -- Tentar resolver automaticamente como fallback
        SetTimeout(3000, function()
            AdminAI.AttemptAutoResolve(playerId, analysis, sessionId)
        end)
        -- Log do fallback
        AdminAI.LogAction(Player.PlayerData.citizenid, "fallback_ia", "Fallback automático: IA/NPC assumiu função por ausência de staff")
    end
end

-- Exports
exports('ProcessHelpRequest', AdminAI.ProcessHelpRequest)
exports('GetSessionStatus', function(sessionId) return AdminAI.ActiveSessions[sessionId] end)
exports('GetStatistics', function() return AdminAI.Statistics end)
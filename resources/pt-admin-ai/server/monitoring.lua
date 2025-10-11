-- Sistema de Monitorização e Detecção Automática
local QBCore = exports['qb-core']:GetCoreObject()

-- Iniciar monitorização automática
function AdminAI.StartMonitoring()
    print("👁️ Sistema de monitorização ARIA ativado!")
    
    -- Monitorização de jogadores presos
    CreateThread(function()
        while true do
            Wait(30000) -- Verificar a cada 30 segundos
            AdminAI.MonitorStuckPlayers()
        end
    end)
    
    -- Monitorização de anomalias económicas
    CreateThread(function()
        while true do
            Wait(300000) -- Verificar a cada 5 minutos
            AdminAI.MonitorEconomicAnomalies()
        end
    end)
    
    -- Monitorização de performance
    CreateThread(function()
        while true do
            Wait(60000) -- Verificar a cada minuto
            AdminAI.MonitorPerformance()
        end
    end)
end

-- Monitorizar jogadores presos
function AdminAI.MonitorStuckPlayers()
    local players = QBCore.Functions.GetQBPlayers()
    
    for playerId, Player in pairs(players) do
        TriggerClientEvent('pt-admin-ai:checkIfStuck', playerId)
    end
end

-- Monitorizar anomalias económicas
function AdminAI.MonitorEconomicAnomalies()
    -- Verificar transações suspeitas
    local suspiciousTransactions = MySQL.query.await([[
        SELECT citizenid, COUNT(*) as transaction_count, SUM(amount) as total_amount
        FROM player_transactions 
        WHERE created_at > DATE_SUB(NOW(), INTERVAL 1 HOUR)
        GROUP BY citizenid 
        HAVING transaction_count > 50 OR total_amount > 1000000
    ]])
    
    if suspiciousTransactions then
        for _, transaction in ipairs(suspiciousTransactions) do
            AdminAI.FlagSuspiciousActivity(transaction.citizenid, "economic_anomaly", {
                transaction_count = transaction.transaction_count,
                total_amount = transaction.total_amount
            })
        end
    end
end

-- Monitorizar performance do servidor
function AdminAI.MonitorPerformance()
    -- Verificar FPS médio dos jogadores
    TriggerClientEvent('pt-admin-ai:reportPerformance', -1)
end

-- Sinalizar atividade suspeita
function AdminAI.FlagSuspiciousActivity(citizenid, activityType, data)
    local Player = QBCore.Functions.GetPlayerByCitizenId(citizenid)
    if not Player then return end
    
    local flag = {
        citizenid = citizenid,
        activity_type = activityType,
        data = data,
        confidence = 0.8,
        flagged_at = os.time(),
        investigated = false
    }
    
    -- Salvar na base de dados
    MySQL.insert('INSERT INTO pt_admin_ai_flags (citizenid, flag_data, created_at) VALUES (?, ?, ?)', {
        citizenid,
        json.encode(flag),
        os.date('%Y-%m-%d %H:%M:%S')
    })
    
    -- Notificar administradores se confidence for alta
    if flag.confidence > 0.9 then
        AdminAI.NotifyAdmins(Player.PlayerData.source, {
            problem_type = activityType,
            severity = "high",
            confidence = flag.confidence,
            requires_escalation = true
        }, "FLAG_" .. os.time())
    end
end

-- Notificar administradores
function AdminAI.NotifyAdmins(playerId, analysis, sessionId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return end
    
    local adminGroups = Config.AdminAI.notifications.admin_groups
    local players = QBCore.Functions.GetQBPlayers()
    
    for adminId, AdminPlayer in pairs(players) do
        local playerGroup = QBCore.Functions.GetPermission(adminId)
        
        for _, group in ipairs(adminGroups) do
            if playerGroup == group then
                TriggerClientEvent('pt-admin-ai:adminNotification', adminId, {
                    player_name = Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname,
                    player_id = playerId,
                    citizenid = Player.PlayerData.citizenid,
                    problem_type = analysis.problem_type,
                    severity = analysis.severity,
                    confidence = analysis.confidence,
                    session_id = sessionId,
                    timestamp = os.time()
                })
                break
            end
        end
    end
    
    -- Log no Discord se configurado
    if Config.AdminAI.notifications.discord_webhook ~= "" then
        AdminAI.SendDiscordNotification(Player, analysis, sessionId)
    end
end

-- Enviar notificação Discord
function AdminAI.SendDiscordNotification(Player, analysis, sessionId)
    local embed = {
        title = "🤖 ARIA - Escalação Automática",
        description = "Um problema foi escalado para atenção administrativa",
        color = analysis.severity == "critical" and 16711680 or analysis.severity == "high" and 16753920 or 65535,
        fields = {
            {
                name = "👤 Jogador",
                value = Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname,
                inline = true
            },
            {
                name = "🆔 ID",
                value = tostring(Player.PlayerData.source),
                inline = true
            },
            {
                name = "🔍 Tipo de Problema",
                value = analysis.problem_type,
                inline = true
            },
            {
                name = "⚠️ Severidade",
                value = analysis.severity,
                inline = true
            },
            {
                name = "📊 Confiança",
                value = string.format("%.2f%%", analysis.confidence * 100),
                inline = true
            },
            {
                name = "🎫 Sessão",
                value = sessionId,
                inline = true
            }
        },
        timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
    }
    
    PerformHttpRequest(Config.AdminAI.notifications.discord_webhook, function(err, text, headers) end, 'POST', json.encode({
        embeds = {embed}
    }), {['Content-Type'] = 'application/json'})
end

-- Aprender com sucessos
function AdminAI.LearnFromSuccess(problemType, solutions)
    if not AdminAI.LearningData[problemType] then
        AdminAI.LearningData[problemType] = {
            success_count = 0,
            total_attempts = 0,
            success_rate = 0.0,
            effective_solutions = {}
        }
    end
    
    local learningData = AdminAI.LearningData[problemType]
    learningData.success_count = learningData.success_count + 1
    learningData.total_attempts = learningData.total_attempts + 1
    learningData.success_rate = learningData.success_count / learningData.total_attempts
    
    -- Atualizar soluções eficazes
    for _, solution in ipairs(solutions) do
        if not learningData.effective_solutions[solution] then
            learningData.effective_solutions[solution] = 0
        end
        learningData.effective_solutions[solution] = learningData.effective_solutions[solution] + 1
    end
    
    -- Salvar na base de dados
    MySQL.insert('INSERT INTO pt_admin_ai_learning (problem_type, learning_data, updated_at) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE learning_data = VALUES(learning_data), updated_at = VALUES(updated_at)', {
        problemType,
        json.encode(learningData),
        os.date('%Y-%m-%d %H:%M:%S')
    })
end

-- Verificar limites de uso
function AdminAI.CheckLimits(citizenid)
    local today = os.date('%Y-%m-%d')
    
    -- Verificar uso diário
    local dailyUsage = MySQL.query.await('SELECT COUNT(*) as count FROM pt_admin_ai_sessions WHERE citizenid = ? AND DATE(created_at) = ?', {
        citizenid, today
    })
    
    if dailyUsage and dailyUsage[1] and dailyUsage[1].count >= Config.AdminAI.limits.max_daily_interactions then
        return false
    end
    
    -- Verificar cooldown
    local lastUsage = MySQL.query.await('SELECT created_at FROM pt_admin_ai_sessions WHERE citizenid = ? ORDER BY created_at DESC LIMIT 1', {
        citizenid
    })
    
    if lastUsage and lastUsage[1] then
        local lastTime = os.time(os.date("*t", lastUsage[1].created_at))
        local timeDiff = os.time() - lastTime
        
        if timeDiff < Config.AdminAI.limits.cooldown_between_requests then
            return false
        end
    end
    
    return true
end

-- Limpeza de dados antigos
function AdminAI.CleanupOldData()
    local cutoffDate = os.date('%Y-%m-%d %H:%M:%S', os.time() - (Config.AdminAI.ai_settings.learning_retention * 24 * 3600))
    
    -- Limpar sessões antigas
    MySQL.execute('DELETE FROM pt_admin_ai_sessions WHERE created_at < ? AND status IN ("resolved", "escalated")', {cutoffDate})
    
    -- Limpar flags antigas investigadas
    MySQL.execute('DELETE FROM pt_admin_ai_flags WHERE created_at < ? AND investigated = TRUE', {cutoffDate})
    
    print("🧹 Limpeza automática de dados ARIA concluída")
end

-- Log de ações
function AdminAI.LogAction(citizenid, actionType, description)
    MySQL.insert('INSERT INTO pt_admin_ai_logs (citizenid, action_type, description, created_at) VALUES (?, ?, ?, ?)', {
        citizenid,
        actionType,
        description,
        os.date('%Y-%m-%d %H:%M:%S')
    })
end

-- Fornecer informações sem resolução automática
function AdminAI.ProvideInformation(playerId, analysis, sessionId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return end
    
    local infoMessages = {
        stuck = "🆘 Se estiver preso, tente usar /unstuck ou contacte um administrador.",
        vehicle = "🚗 Verifique a sua garagem ou contacte o seguro do veículo.",
        inventory = "🎒 Tente relogar ou use /refreshinv se disponível.",
        money = "💰 Verifique o seu saldo no banco ou ATM mais próximo.",
        job = "👔 Certifique-se que está em serviço e na localização correta.",
        housing = "🏠 Verifique se tem as chaves corretas ou contacte a imobiliária.",
        phone = "📱 Tente reiniciar o telemóvel no menu de configurações."
    }
    
    local info = infoMessages[analysis.problem_type] or "ℹ️ Problema reconhecido. Um administrador irá ajudar em breve."
    
    TriggerClientEvent('pt-admin-ai:showResponse', playerId, {
        type = "information",
        message = info,
        helpful_tips = true
    })
    
    -- Marcar como informação fornecida
    local session = AdminAI.ActiveSessions[sessionId]
    session.status = "information_provided"
    
    MySQL.update('UPDATE pt_admin_ai_sessions SET request_data = ?, status = ? WHERE session_id = ?', {
        json.encode(session),
        session.status,
        sessionId
    })
end

-- Eventos do servidor
RegisterNetEvent('pt-admin-ai:playerReportedStuck', function(location, duration)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    
    -- Auto-resolver se estiver preso há mais de 2 minutos
    if duration > 120 then
        local sessionId = AdminAI.ProcessHelpRequest(src, "Jogador preso automaticamente detectado", "stuck")
    end
end)

RegisterNetEvent('pt-admin-ai:performanceReport', function(fps, ping, entities)
    local src = source
    
    -- Verificar performance baixa
    if fps < 30 or ping > 200 or entities > 2000 then
        AdminAI.FlagSuspiciousActivity(Player.PlayerData.citizenid, "performance_issue", {
            fps = fps,
            ping = ping,
            entities = entities
        })
    end
end)
-- Eventos de Integração do Sistema de Empréstimos
local QBCore = exports['qb-core']:GetCoreObject()

-- Integração com Sistema de Veículos
RegisterNetEvent('pt-loans:requestVehicleFinancing', function(vehicleData)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    
    -- Verificar elegibilidade para crédito automóvel
    local eligibility = LoanSystem.AnalyzeLoanEligibility(src, 'vehicle', vehicleData.price, vehicleData.preferred_bank or 'CGD')
    
    if eligibility then
        -- Sugerir financiamento automático
        local maxFinancing = vehicleData.price * 0.95 -- 95% LTV
        local suggestedTerms = {
            amount = maxFinancing,
            term_months = 60, -- 5 anos padrão
            vehicle_info = vehicleData
        }
        
        TriggerClientEvent('pt-loans:showVehicleFinancingOffer', src, suggestedTerms)
    else
        TriggerClientEvent('QBCore:Notify', src, "❌ Não elegível para financiamento automóvel", "error")
    end
end)

-- Integração com Sistema Imobiliário
RegisterNetEvent('pt-loans:requestMortgage', function(propertyData)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    
    -- Análise para crédito habitação
    local eligibility = LoanSystem.AnalyzeLoanEligibility(src, 'mortgage', propertyData.price, propertyData.preferred_bank or 'BCP')
    
    if eligibility then
        local maxMortgage = propertyData.price * 0.90 -- 90% LTV
        local suggestedTerms = {
            amount = maxMortgage,
            term_months = 360, -- 30 anos padrão
            property_info = propertyData
        }
        
        TriggerClientEvent('pt-loans:showMortgageOffer', src, suggestedTerms)
    else
        TriggerClientEvent('QBCore:Notify', src, "❌ Não elegível para crédito habitação", "error")
    end
end)

-- Integração com Sistema Empresarial
RegisterNetEvent('pt-loans:requestBusinessLoan', function(businessData)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    
    -- Verificar se já é proprietário de empresa
    local businessOwnership = exports['pt-vehicle-system']:GetPlayerBusinesses(citizenid)
    
    if businessOwnership and #businessOwnership > 0 then
        -- Crédito para expansão
        local maxLoan = businessData.expansion_value or 100000
        local suggestedTerms = {
            amount = maxLoan,
            term_months = 84, -- 7 anos
            business_info = businessData,
            loan_purpose = "expansion"
        }
        
        TriggerClientEvent('pt-loans:showBusinessLoanOffer', src, suggestedTerms)
    else
        -- Crédito para aquisição
        local eligibility = LoanSystem.AnalyzeLoanEligibility(src, 'business', businessData.price, businessData.preferred_bank or 'ST')
        
        if eligibility then
            local maxLoan = businessData.price * 0.80 -- 80% do valor
            local suggestedTerms = {
                amount = maxLoan,
                term_months = 120, -- 10 anos
                business_info = businessData,
                loan_purpose = "acquisition"
            }
            
            TriggerClientEvent('pt-loans:showBusinessLoanOffer', src, suggestedTerms)
        end
    end
end)

-- Sistema de Notificações Avançadas
CreateThread(function()
    while true do
        Wait(3600000) -- Verificar a cada hora
        
        -- Verificar pagamentos que vencem nas próximas 24h
        local upcomingPayments = MySQL.query.await([[
            SELECT l.citizenid, l.loan_id, l.loan_data 
            FROM pt_loans l 
            WHERE l.status = 'active' 
            AND l.next_payment_date = CURDATE() + INTERVAL 1 DAY
        ]])
        
        if upcomingPayments then
            for _, payment in ipairs(upcomingPayments) do
                local loanData = json.decode(payment.loan_data)
                local Player = QBCore.Functions.GetPlayerByCitizenId(payment.citizenid)
                
                if Player then
                    TriggerClientEvent('pt-loans:paymentReminder', Player.PlayerData.source, 
                        loanData.monthly_payment, 1)
                end
                
                -- Registrar notificação na base de dados
                MySQL.insert('INSERT INTO pt_loan_notifications (citizenid, loan_id, notification_type, message, scheduled_for) VALUES (?, ?, ?, ?, ?)', {
                    payment.citizenid,
                    payment.loan_id,
                    'payment_reminder',
                    string.format("Prestação de €%.2f vence amanhã", loanData.monthly_payment),
                    os.date('%Y-%m-%d %H:%M:%S', os.time() + 86400)
                })
            end
        end
        
        -- Verificar pagamentos que vencem hoje
        local todayPayments = MySQL.query.await([[
            SELECT l.citizenid, l.loan_id, l.loan_data 
            FROM pt_loans l 
            WHERE l.status = 'active' 
            AND l.next_payment_date = CURDATE()
        ]])
        
        if todayPayments then
            for _, payment in ipairs(todayPayments) do
                local loanData = json.decode(payment.loan_data)
                local Player = QBCore.Functions.GetPlayerByCitizenId(payment.citizenid)
                
                if Player then
                    TriggerClientEvent('pt-loans:paymentReminder', Player.PlayerData.source, 
                        loanData.monthly_payment, 0)
                end
            end
        end
    end
end)

-- Sistema de Relatórios para Administradores
RegisterCommand('loanreport', function(source, args, rawCommand)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    if not Player or not QBCore.Functions.HasPermission(src, 'admin') then
        TriggerClientEvent('QBCore:Notify', src, "❌ Sem permissões", "error")
        return
    end
    
    local reportType = args[1] or 'summary'
    
    if reportType == 'summary' then
        -- Relatório resumo
        local summary = MySQL.query.await([[
            SELECT 
                COUNT(*) as total_loans,
                SUM(CAST(JSON_UNQUOTE(JSON_EXTRACT(loan_data, '$.principal')) AS DECIMAL(15,2))) as total_principal,
                SUM(CAST(JSON_UNQUOTE(JSON_EXTRACT(loan_data, '$.remaining_balance')) AS DECIMAL(15,2))) as total_outstanding,
                AVG(CAST(JSON_UNQUOTE(JSON_EXTRACT(loan_data, '$.interest_rate')) AS DECIMAL(5,4))) * 100 as avg_interest_rate
            FROM pt_loans 
            WHERE status = 'active'
        ]])
        
        if summary and summary[1] then
            local data = summary[1]
            TriggerClientEvent('QBCore:Notify', src, 
                string.format("📊 RELATÓRIO DE EMPRÉSTIMOS\n💰 Total: %d empréstimos\n💵 Principal: €%.2f\n📈 Em dívida: €%.2f\n📊 Taxa média: %.2f%%", 
                data.total_loans, data.total_principal, data.total_outstanding, data.avg_interest_rate), 
                "primary", 15000)
        end
        
    elseif reportType == 'overdue' then
        -- Empréstimos em atraso
        local overdue = MySQL.query.await([[
            SELECT citizenid, loan_id, next_payment_date, loan_data
            FROM pt_loans 
            WHERE status = 'active' 
            AND next_payment_date < CURDATE()
            ORDER BY next_payment_date ASC
        ]])
        
        if overdue then
            TriggerClientEvent('QBCore:Notify', src, 
                string.format("⚠️ EMPRÉSTIMOS EM ATRASO: %d", #overdue), 
                "error", 10000)
            
            for _, loan in ipairs(overdue) do
                local loanData = json.decode(loan.loan_data)
                print(string.format("🔴 Atraso: %s - €%.2f (venceu: %s)", 
                    loan.citizenid, loanData.monthly_payment, loan.next_payment_date))
            end
        end
        
    elseif reportType == 'creditscores' then
        -- Distribuição de credit scores
        local scores = MySQL.query.await([[
            SELECT 
                SUM(CASE WHEN credit_score >= 750 THEN 1 ELSE 0 END) as excellent,
                SUM(CASE WHEN credit_score >= 650 AND credit_score < 750 THEN 1 ELSE 0 END) as good,
                SUM(CASE WHEN credit_score >= 500 AND credit_score < 650 THEN 1 ELSE 0 END) as fair,
                SUM(CASE WHEN credit_score >= 300 AND credit_score < 500 THEN 1 ELSE 0 END) as poor,
                SUM(CASE WHEN credit_score < 300 THEN 1 ELSE 0 END) as very_poor,
                AVG(credit_score) as average_score
            FROM pt_credit_scores
        ]])
        
        if scores and scores[1] then
            local data = scores[1]
            TriggerClientEvent('QBCore:Notify', src, 
                string.format("📊 CREDIT SCORES\n🌟 Excelente: %d\n✅ Bom: %d\n⚡ Razoável: %d\n⚠️ Fraco: %d\n🔴 Muito Fraco: %d\n📈 Média: %.0f", 
                data.excellent, data.good, data.fair, data.poor, data.very_poor, data.average_score), 
                "primary", 15000)
        end
    end
end, true)

-- Comando para forçar pagamento (admin)
RegisterCommand('forcepayment', function(source, args, rawCommand)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    if not Player or not QBCore.Functions.HasPermission(src, 'admin') then
        TriggerClientEvent('QBCore:Notify', src, "❌ Sem permissões", "error")
        return
    end
    
    local loanId = args[1]
    if not loanId then
        TriggerClientEvent('QBCore:Notify', src, "❌ Use: /forcepayment [loan_id]", "error")
        return
    end
    
    local loan = MySQL.query.await('SELECT * FROM pt_loans WHERE loan_id = ? AND status = "active"', {loanId})
    if not loan or not loan[1] then
        TriggerClientEvent('QBCore:Notify', src, "❌ Empréstimo não encontrado", "error")
        return
    end
    
    local loanData = json.decode(loan[1].loan_data)
    LoanSystem.ProcessLoanPayment(loan[1].citizenid, loanData)
    
    TriggerClientEvent('QBCore:Notify', src, 
        string.format("✅ Pagamento forçado para empréstimo %s", loanId), 
        "success")
end, true)

-- Comando para ajustar credit score (admin)
RegisterCommand('setcreditscore', function(source, args, rawCommand)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    if not Player or not QBCore.Functions.HasPermission(src, 'admin') then
        TriggerClientEvent('QBCore:Notify', src, "❌ Sem permissões", "error")
        return
    end
    
    local targetId = tonumber(args[1])
    local newScore = tonumber(args[2])
    
    if not targetId or not newScore then
        TriggerClientEvent('QBCore:Notify', src, "❌ Use: /setcreditscore [player_id] [score]", "error")
        return
    end
    
    if newScore < 0 or newScore > 850 then
        TriggerClientEvent('QBCore:Notify', src, "❌ Score deve ser entre 0 e 850", "error")
        return
    end
    
    local TargetPlayer = QBCore.Functions.GetPlayer(targetId)
    if not TargetPlayer then
        TriggerClientEvent('QBCore:Notify', src, "❌ Jogador não encontrado", "error")
        return
    end
    
    local citizenid = TargetPlayer.PlayerData.citizenid
    local currentScore = LoanSystem.GetCreditScore(citizenid)
    local change = newScore - currentScore
    
    LoanSystem.UpdatePlayerCreditScore(citizenid, change, "Ajuste administrativo")
    
    TriggerClientEvent('QBCore:Notify', src, 
        string.format("✅ Credit score de %s ajustado para %d", 
        TargetPlayer.PlayerData.charinfo.firstname, newScore), 
        "success")
    
    TriggerClientEvent('QBCore:Notify', targetId, 
        string.format("📊 Seu credit score foi ajustado para %d pontos", newScore), 
        "primary")
end, true)

-- Exports para outros recursos
exports('GetPlayerCreditScore', function(citizenid)
    return LoanSystem.GetCreditScore(citizenid)
end)

exports('GetPlayerLoans', function(citizenid)
    local loans = MySQL.query.await('SELECT * FROM pt_loans WHERE citizenid = ? AND status = "active"', {citizenid})
    local result = {}
    
    if loans then
        for _, loan in ipairs(loans) do
            local loanData = json.decode(loan.loan_data)
            table.insert(result, loanData)
        end
    end
    
    return result
end)

exports('CalculateDebtRatio', function(citizenid)
    local loans = exports['pt-banking-loans']:GetPlayerLoans(citizenid)
    local totalMonthlyPayment = 0
    
    for _, loan in ipairs(loans) do
        totalMonthlyPayment = totalMonthlyPayment + loan.monthly_payment
    end
    
    -- Obter salário do contrato de trabalho
    local jobContract = MySQL.query.await('SELECT * FROM pt_job_contracts WHERE citizenid = ? ORDER BY created_at DESC LIMIT 1', {citizenid})
    local monthlySalary = 0
    
    if jobContract and jobContract[1] then
        local contractData = json.decode(jobContract[1].contract_data)
        monthlySalary = contractData.net_salary or 0
    end
    
    if monthlySalary > 0 then
        return totalMonthlyPayment / monthlySalary
    else
        return 0
    end
end)

-- Evento para notificar outros sistemas sobre mudanças de credit score
AddEventHandler('pt-loans:creditScoreUpdated', function(citizenid, newScore, oldScore, reason)
    -- Notificar sistema de seguros
    TriggerEvent('pt-insurance:updateRiskProfile', citizenid, newScore)
    
    -- Notificar sistema imobiliário
    TriggerEvent('pt-housing:updateCreditRating', citizenid, newScore)
    
    -- Notificar sistema de veículos
    TriggerEvent('pt-vehicle-system:updateFinancingOptions', citizenid, newScore)
end)
-- Sistema de Pagamentos e Gestão de Empréstimos
local QBCore = exports['qb-core']:GetCoreObject()

-- Processar pagamentos mensais
function LoanSystem.ProcessMonthlyPayments()
    local today = os.date('%Y-%m-%d')
    local loans = MySQL.query.await('SELECT * FROM pt_loans WHERE status = "active" AND next_payment_date <= ?', {today})
    
    if not loans then return end
    
    print(string.format("💰 Processando %d pagamentos de empréstimos...", #loans))
    
    for _, loanRow in ipairs(loans) do
        local loanData = json.decode(loanRow.loan_data)
        LoanSystem.ProcessLoanPayment(loanRow.citizenid, loanData)
    end
end

-- Processar pagamento individual
function LoanSystem.ProcessLoanPayment(citizenid, loanData)
    local Player = QBCore.Functions.GetPlayerByCitizenId(citizenid)
    
    -- Tentar debitar automaticamente
    local paymentSuccess = false
    
    if Player then
        paymentSuccess = Player.Functions.RemoveMoney('bank', loanData.monthly_payment, 'loan-payment')
        
        if paymentSuccess then
            TriggerClientEvent('QBCore:Notify', Player.PlayerData.source, 
                string.format("💰 Prestação paga automaticamente: €%.2f", loanData.monthly_payment), 
                "success")
        else
            TriggerClientEvent('QBCore:Notify', Player.PlayerData.source, 
                string.format("⚠️ Saldo insuficiente para prestação: €%.2f", loanData.monthly_payment), 
                "error")
        end
    else
        -- Jogador offline - verificar saldo na base de dados
        local playerData = MySQL.query.await('SELECT bank FROM players WHERE citizenid = ?', {citizenid})
        if playerData and playerData[1] and playerData[1].bank >= loanData.monthly_payment then
            MySQL.update('UPDATE players SET bank = bank - ? WHERE citizenid = ?', {
                loanData.monthly_payment,
                citizenid
            })
            paymentSuccess = true
        end
    end
    
    if paymentSuccess then
        -- Atualizar empréstimo
        loanData.payments_made = loanData.payments_made + 1
        loanData.remaining_balance = loanData.remaining_balance - (loanData.monthly_payment - (loanData.remaining_balance * (loanData.interest_rate / 12)))
        
        -- Calcular próxima data de pagamento
        local nextPaymentDate = os.date('%Y-%m-%d', os.time() + (30 * 24 * 3600))
        loanData.next_payment_date = nextPaymentDate
        
        -- Verificar se empréstimo foi totalmente pago
        if loanData.payments_made >= loanData.term_months or loanData.remaining_balance <= 0 then
            loanData.status = "paid_off"
            loanData.completed_at = os.time()
            
            -- Melhorar credit score significativamente
            LoanSystem.UpdatePlayerCreditScore(citizenid, 50, "Empréstimo totalmente pago")
            
            if Player then
                TriggerClientEvent('QBCore:Notify', Player.PlayerData.source, 
                    Config.Messages.loan_paid_off, "success", 15000)
            end
        else
            -- Melhorar credit score por pagamento em dia
            LoanSystem.UpdatePlayerCreditScore(citizenid, 5, "Pagamento em dia")
        end
        
        -- Salvar na base de dados
        MySQL.update('UPDATE pt_loans SET loan_data = ?, next_payment_date = ?, status = ? WHERE loan_id = ?', {
            json.encode(loanData),
            nextPaymentDate,
            loanData.status,
            loanData.loan_id
        })
        
        -- Registrar transação
        LoanSystem.RecordLoanTransaction(loanData.loan_id, citizenid, loanData.monthly_payment, "payment")
        
    else
        -- Pagamento em atraso
        LoanSystem.HandleLatePayment(citizenid, loanData)
    end
end

-- Lidar com pagamentos em atraso
function LoanSystem.HandleLatePayment(citizenid, loanData)
    local Player = QBCore.Functions.GetPlayerByCitizenId(citizenid)
    
    -- Aplicar multa por atraso
    local lateFee = Config.LoanSystem.fees.late_payment
    loanData.remaining_balance = loanData.remaining_balance + lateFee
    
    -- Reduzir credit score
    LoanSystem.UpdatePlayerCreditScore(citizenid, -20, "Pagamento em atraso")
    
    -- Contar dias de atraso
    if not loanData.late_payments then
        loanData.late_payments = 0
    end
    loanData.late_payments = loanData.late_payments + 1
    
    -- Verificar se deve ser enviado para incumprimento
    if loanData.late_payments >= 3 then
        loanData.status = "default"
        loanData.defaulted_at = os.time()
        
        -- Penalização severa no credit score
        LoanSystem.UpdatePlayerCreditScore(citizenid, -100, "Incumprimento de empréstimo")
        
        if Player then
            TriggerClientEvent('QBCore:Notify', Player.PlayerData.source, 
                "🚨 EMPRÉSTIMO EM INCUMPRIMENTO! Contacte o banco urgentemente.", 
                "error", 20000)
        end
    else
        if Player then
            TriggerClientEvent('QBCore:Notify', Player.PlayerData.source, 
                string.format("⚠️ Prestação em atraso + multa €%d. Total devido: €%.2f", 
                lateFee, loanData.monthly_payment + lateFee), 
                "error", 15000)
        end
    end
    
    -- Atualizar na base de dados
    MySQL.update('UPDATE pt_loans SET loan_data = ?, status = ? WHERE loan_id = ?', {
        json.encode(loanData),
        loanData.status,
        loanData.loan_id
    })
    
    -- Registrar multa
    LoanSystem.RecordLoanTransaction(loanData.loan_id, citizenid, lateFee, "late_fee")
end

-- Atualizar credit score do jogador
function LoanSystem.UpdatePlayerCreditScore(citizenid, change, reason)
    local currentScore = LoanSystem.GetCreditScore(citizenid)
    local newScore = math.max(0, math.min(850, currentScore + change))
    
    LoanSystem.PlayerCreditScores[citizenid] = newScore
    
    -- Salvar na base de dados
    MySQL.update('UPDATE pt_credit_scores SET credit_score = ?, last_update = ? WHERE citizenid = ?', {
        newScore,
        os.date('%Y-%m-%d %H:%M:%S'),
        citizenid
    })
    
    -- Registrar histórico
    MySQL.insert('INSERT INTO pt_credit_history (citizenid, old_score, new_score, change_amount, reason, created_at) VALUES (?, ?, ?, ?, ?, ?)', {
        citizenid,
        currentScore,
        newScore,
        change,
        reason,
        os.date('%Y-%m-%d %H:%M:%S')
    })
    
    -- Notificar jogador se online
    local Player = QBCore.Functions.GetPlayerByCitizenId(citizenid)
    if Player then
        local rating = LoanSystem.GetCreditRating(newScore)
        TriggerClientEvent('QBCore:Notify', Player.PlayerData.source, 
            string.format(Config.Messages.credit_score_updated, newScore, rating), 
            "primary", 8000)
    end
end

-- Obter classificação do credit score
function LoanSystem.GetCreditRating(score)
    for _, range in ipairs(Config.LoanSystem.credit_score.ranges) do
        if score >= range.min and score <= range.max then
            return range.rating
        end
    end
    return "Desconhecido"
end

-- Registrar transação de empréstimo
function LoanSystem.RecordLoanTransaction(loanId, citizenid, amount, type)
    MySQL.insert('INSERT INTO pt_loan_transactions (loan_id, citizenid, amount, transaction_type, created_at) VALUES (?, ?, ?, ?, ?)', {
        loanId,
        citizenid,
        amount,
        type,
        os.date('%Y-%m-%d %H:%M:%S')
    })
end

-- Pagamento manual de prestação
RegisterNetEvent('pt-loans:manualPayment', function(loanId)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    local loan = MySQL.query.await('SELECT * FROM pt_loans WHERE loan_id = ? AND citizenid = ? AND status = "active"', {loanId, citizenid})
    
    if not loan or not loan[1] then
        TriggerClientEvent('QBCore:Notify', src, "❌ Empréstimo não encontrado!", "error")
        return
    end
    
    local loanData = json.decode(loan[1].loan_data)
    
    -- Verificar se há pagamento em atraso
    local paymentAmount = loanData.monthly_payment
    if loanData.late_payments and loanData.late_payments > 0 then
        paymentAmount = paymentAmount + Config.LoanSystem.fees.late_payment
    end
    
    if Player.Functions.RemoveMoney('bank', paymentAmount, 'manual-loan-payment') then
        LoanSystem.ProcessLoanPayment(citizenid, loanData)
        TriggerClientEvent('QBCore:Notify', src, 
            string.format("✅ Prestação paga manualmente: €%.2f", paymentAmount), 
            "success")
    else
        TriggerClientEvent('QBCore:Notify', src, 
            string.format("💳 Saldo insuficiente. Necessário: €%.2f", paymentAmount), 
            "error")
    end
end)

-- Liquidação antecipada
RegisterNetEvent('pt-loans:earlyRepayment', function(loanId)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    local loan = MySQL.query.await('SELECT * FROM pt_loans WHERE loan_id = ? AND citizenid = ? AND status = "active"', {loanId, citizenid})
    
    if not loan or not loan[1] then
        TriggerClientEvent('QBCore:Notify', src, "❌ Empréstimo não encontrado!", "error")
        return
    end
    
    local loanData = json.decode(loan[1].loan_data)
    
    -- Calcular valor da liquidação antecipada
    local earlyRepaymentFee = loanData.remaining_balance * Config.LoanSystem.fees.early_repayment
    local totalAmount = loanData.remaining_balance + earlyRepaymentFee
    
    if Player.Functions.RemoveMoney('bank', totalAmount, 'early-loan-repayment') then
        -- Marcar empréstimo como pago
        loanData.status = "paid_off"
        loanData.completed_at = os.time()
        loanData.early_repayment = true
        
        MySQL.update('UPDATE pt_loans SET loan_data = ?, status = ? WHERE loan_id = ?', {
            json.encode(loanData),
            'paid_off',
            loanId
        })
        
        -- Melhorar credit score
        LoanSystem.UpdatePlayerCreditScore(citizenid, 30, "Liquidação antecipada")
        
        TriggerClientEvent('QBCore:Notify', src, 
            string.format("🎉 Empréstimo liquidado antecipadamente!\n💰 Total pago: €%.2f (inclui comissão de %.1f%%)", 
            totalAmount, Config.LoanSystem.fees.early_repayment * 100), 
            "success", 15000)
        
        -- Registrar transação
        LoanSystem.RecordLoanTransaction(loanId, citizenid, totalAmount, "early_repayment")
    else
        TriggerClientEvent('QBCore:Notify', src, 
            string.format("💳 Saldo insuficiente para liquidação.\nNecessário: €%.2f (capital + comissão)", totalAmount), 
            "error")
    end
end)

-- Obter empréstimos do jogador
RegisterNetEvent('pt-loans:getPlayerLoans', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    local loans = MySQL.query.await('SELECT * FROM pt_loans WHERE citizenid = ? ORDER BY created_at DESC', {citizenid})
    local creditScore = LoanSystem.GetCreditScore(citizenid)
    
    local loanData = {}
    if loans then
        for _, loan in ipairs(loans) do
            local data = json.decode(loan.loan_data)
            data.db_id = loan.id
            table.insert(loanData, data)
        end
    end
    
    TriggerClientEvent('pt-loans:receiveLoanData', src, {
        loans = loanData,
        credit_score = creditScore,
        credit_rating = LoanSystem.GetCreditRating(creditScore)
    })
end)
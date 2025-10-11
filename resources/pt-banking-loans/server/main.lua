local QBCore = exports['qb-core']:GetCoreObject()

-- Sistema Principal de Empréstimos
local LoanSystem = {}
LoanSystem.ActiveApplications = {}
LoanSystem.PlayerCreditScores = {}

-- Inicializar sistema
CreateThread(function()
    print("🏦 Sistema de Empréstimos Bancários Portugueses iniciado!")
    
    -- Carregar credit scores dos jogadores
    LoanSystem.LoadCreditScores()
    
    -- Sistema de pagamentos automáticos (executa a cada hora)
    CreateThread(function()
        while true do
            Wait(3600000) -- 1 hora
            LoanSystem.ProcessMonthlyPayments()
        end
    end)
    
    -- Atualizar credit scores diariamente
    CreateThread(function()
        while true do
            Wait(86400000) -- 24 horas
            LoanSystem.UpdateCreditScores()
        end
    end)
end)

-- Carregar credit scores
function LoanSystem.LoadCreditScores()
    local result = MySQL.query.await('SELECT citizenid, credit_score FROM pt_credit_scores')
    if result then
        for _, row in ipairs(result) do
            LoanSystem.PlayerCreditScores[row.citizenid] = row.credit_score
        end
    end
    print("📊 " .. #result .. " credit scores carregados!")
end

-- Calcular Credit Score inicial
function LoanSystem.CalculateInitialCreditScore(citizenid)
    -- Verifica histórico de transações, salário, etc.
    local score = Config.LoanSystem.credit_score.starting_score
    
    -- Ajustes baseados no perfil do jogador
    local playerData = MySQL.query.await('SELECT * FROM players WHERE citizenid = ?', {citizenid})
    if playerData and playerData[1] then
        local player = playerData[1]
        
        -- Bonus por tempo de jogo
        local daysPlayed = math.floor((os.time() - player.created_at) / 86400)
        if daysPlayed > 30 then
            score = score + math.min(50, daysPlayed / 2)
        end
        
        -- Bonus por saldo bancário
        if player.bank > 10000 then
            score = score + 25
        elseif player.bank > 5000 then
            score = score + 15
        end
    end
    
    return math.min(850, math.max(300, score))
end

-- Obter ou criar credit score
function LoanSystem.GetCreditScore(citizenid)
    if not LoanSystem.PlayerCreditScores[citizenid] then
        local score = LoanSystem.CalculateInitialCreditScore(citizenid)
        LoanSystem.PlayerCreditScores[citizenid] = score
        
        -- Salvar na base de dados
        MySQL.insert('INSERT INTO pt_credit_scores (citizenid, credit_score, last_update) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE credit_score = VALUES(credit_score)', {
            citizenid, score, os.date('%Y-%m-%d %H:%M:%S')
        })
    end
    
    return LoanSystem.PlayerCreditScores[citizenid]
end

-- Analisar elegibilidade para empréstimo
function LoanSystem.AnalyzeLoanEligibility(playerId, loanType, amount, bankCode)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false, "Jogador não encontrado" end
    
    local citizenid = Player.PlayerData.citizenid
    local creditScore = LoanSystem.GetCreditScore(citizenid)
    
    -- Encontrar banco
    local bank = nil
    for _, b in ipairs(Config.LoanSystem.banks) do
        if b.code == bankCode then
            bank = b
            break
        end
    end
    
    if not bank then return false, "Banco não encontrado" end
    
    -- Verificar tipo de empréstimo
    local loanConfig = Config.LoanSystem.loan_types[loanType]
    if not loanConfig then return false, "Tipo de empréstimo inválido" end
    
    -- Verificações básicas
    if amount < loanConfig.min_amount then
        return false, string.format("Valor mínimo: €%s", loanConfig.min_amount)
    end
    
    if amount > bank.max_amounts[loanType] then
        return false, string.format("Valor máximo para este banco: €%s", bank.max_amounts[loanType])
    end
    
    -- Verificar credit score
    if creditScore < bank.requirements.min_credit_score then
        return false, string.format("Credit score insuficiente (mínimo: %d)", bank.requirements.min_credit_score)
    end
    
    -- Verificar salário (se disponível no job contract)
    local jobContract = MySQL.query.await('SELECT * FROM pt_job_contracts WHERE citizenid = ? ORDER BY created_at DESC LIMIT 1', {citizenid})
    local monthlySalary = 0
    
    if jobContract and jobContract[1] then
        local contractData = json.decode(jobContract[1].contract_data)
        monthlySalary = contractData.net_salary or 0
    end
    
    if monthlySalary < bank.requirements.min_salary then
        return false, string.format("Salário mínimo exigido: €%d", bank.requirements.min_salary)
    end
    
    -- Verificar ratio de endividamento
    local existingLoans = MySQL.query.await('SELECT SUM(monthly_payment) as total_debt FROM pt_loans WHERE citizenid = ? AND status = "active"', {citizenid})
    local currentDebt = (existingLoans and existingLoans[1] and existingLoans[1].total_debt) or 0
    
    local debtRatio = (currentDebt) / monthlySalary
    if debtRatio > bank.requirements.max_debt_ratio then
        return false, string.format("Ratio de endividamento muito alto (máximo: %.0f%%)", bank.requirements.max_debt_ratio * 100)
    end
    
    -- Verificar número máximo de empréstimos
    local activeLoans = MySQL.query.await('SELECT COUNT(*) as count FROM pt_loans WHERE citizenid = ? AND status = "active"', {citizenid})
    local loanCount = (activeLoans and activeLoans[1] and activeLoans[1].count) or 0
    
    if loanCount >= Config.SystemSettings.max_active_loans then
        return false, string.format("Máximo de %d empréstimos ativos", Config.SystemSettings.max_active_loans)
    end
    
    return true, "Elegível", {
        credit_score = creditScore,
        monthly_salary = monthlySalary,
        current_debt = currentDebt,
        debt_ratio = debtRatio
    }
end

-- Calcular prestação mensal
function LoanSystem.CalculateMonthlyPayment(principal, annualRate, termMonths)
    local monthlyRate = annualRate / 12
    local payment = principal * (monthlyRate * math.pow(1 + monthlyRate, termMonths)) / (math.pow(1 + monthlyRate, termMonths) - 1)
    return math.ceil(payment * 100) / 100 -- Arredondar para cêntimos
end

-- Submeter pedido de empréstimo
function LoanSystem.SubmitLoanApplication(playerId, applicationData)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    local citizenid = Player.PlayerData.citizenid
    
    -- Verificar se já tem pedido em análise
    if LoanSystem.ActiveApplications[citizenid] then
        TriggerClientEvent('QBCore:Notify', playerId, "❌ Já tem um pedido em análise!", "error")
        return false
    end
    
    -- Analisar elegibilidade
    local eligible, reason, analysis = LoanSystem.AnalyzeLoanEligibility(
        playerId, 
        applicationData.loan_type, 
        applicationData.amount, 
        applicationData.bank_code
    )
    
    if not eligible then
        TriggerClientEvent('QBCore:Notify', playerId, "❌ " .. reason, "error")
        return false
    end
    
    -- Cobrar taxa de análise
    if not Player.Functions.RemoveMoney('bank', Config.LoanSystem.fees.analysis, 'loan-analysis-fee') then
        TriggerClientEvent('QBCore:Notify', playerId, "💳 Saldo insuficiente para taxa de análise (€100)", "error")
        return false
    end
    
    -- Encontrar banco e tipo de empréstimo
    local bank = nil
    for _, b in ipairs(Config.LoanSystem.banks) do
        if b.code == applicationData.bank_code then
            bank = b
            break
        end
    end
    
    local loanConfig = Config.LoanSystem.loan_types[applicationData.loan_type]
    local interestRate = bank.interest_rates[applicationData.loan_type]
    local monthlyPayment = LoanSystem.CalculateMonthlyPayment(applicationData.amount, interestRate, applicationData.term_months)
    
    -- Criar aplicação
    local application = {
        citizenid = citizenid,
        loan_type = applicationData.loan_type,
        bank_code = applicationData.bank_code,
        bank_name = bank.name,
        amount = applicationData.amount,
        term_months = applicationData.term_months,
        interest_rate = interestRate,
        monthly_payment = monthlyPayment,
        processing_fee = loanConfig.processing_fee,
        purpose = applicationData.purpose or "",
        guarantor_citizenid = applicationData.guarantor_citizenid,
        collateral_type = applicationData.collateral_type,
        collateral_value = applicationData.collateral_value,
        submitted_at = os.time(),
        analysis_data = analysis,
        status = "pending"
    }
    
    -- Marcar como em análise
    LoanSystem.ActiveApplications[citizenid] = application
    
    -- Salvar na base de dados
    MySQL.insert('INSERT INTO pt_loan_applications (citizenid, application_data, created_at, status) VALUES (?, ?, ?, ?)', {
        citizenid,
        json.encode(application),
        os.date('%Y-%m-%d %H:%M:%S'),
        'pending'
    })
    
    TriggerClientEvent('QBCore:Notify', playerId, Config.Messages.application_submitted, "primary", 8000)
    
    -- Agendar análise automática
    local approvalTime = Config.SystemSettings.approval_time[applicationData.loan_type] or 300
    
    SetTimeout(approvalTime * 1000, function()
        LoanSystem.ProcessLoanApplication(citizenid, application)
    end)
    
    return true
end

-- Processar aplicação (aprovação/rejeição)
function LoanSystem.ProcessLoanApplication(citizenid, application)
    LoanSystem.ActiveApplications[citizenid] = nil
    
    -- Algoritmo de aprovação baseado em credit score e análise
    local approval_chance = 0.5 -- Base 50%
    
    local creditScore = application.analysis_data.credit_score
    local debtRatio = application.analysis_data.debt_ratio
    
    -- Ajustar baseado no credit score
    if creditScore >= 750 then
        approval_chance = approval_chance + 0.4
    elseif creditScore >= 650 then
        approval_chance = approval_chance + 0.25
    elseif creditScore >= 500 then
        approval_chance = approval_chance + 0.1
    else
        approval_chance = approval_chance - 0.2
    end
    
    -- Ajustar baseado no ratio de dívida
    if debtRatio < 0.15 then
        approval_chance = approval_chance + 0.15
    elseif debtRatio < 0.25 then
        approval_chance = approval_chance + 0.05
    else
        approval_chance = approval_chance - 0.1
    end
    
    -- Ajustar baseado no tipo de empréstimo
    if application.loan_type == "mortgage" and application.collateral_value then
        approval_chance = approval_chance + 0.2
    elseif application.loan_type == "vehicle" and application.collateral_value then
        approval_chance = approval_chance + 0.15
    end
    
    local approved = math.random() < approval_chance
    
    -- Atualizar na base de dados
    MySQL.update('UPDATE pt_loan_applications SET status = ?, processed_at = ? WHERE citizenid = ? AND status = "pending"', {
        approved and 'approved' or 'rejected',
        os.date('%Y-%m-%d %H:%M:%S'),
        citizenid
    })
    
    local Player = QBCore.Functions.GetPlayerByCitizenId(citizenid)
    if Player then
        if approved then
            LoanSystem.ApproveLoan(Player.PlayerData.source, application)
        else
            TriggerClientEvent('QBCore:Notify', Player.PlayerData.source, Config.Messages.rejected, "error", 10000)
        end
    end
end

-- Aprovar empréstimo
function LoanSystem.ApproveLoan(playerId, application)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    
    -- Gerar ID único do empréstimo
    local loanId = "PT" .. math.random(100000, 999999)
    
    -- Calcular valores finais
    local netAmount = application.amount - application.processing_fee
    local totalPayable = application.monthly_payment * application.term_months
    local totalInterest = totalPayable - application.amount
    
    -- Criar empréstimo ativo
    local loan = {
        loan_id = loanId,
        citizenid = citizenid,
        loan_type = application.loan_type,
        bank_code = application.bank_code,
        bank_name = application.bank_name,
        principal = application.amount,
        net_amount = netAmount,
        interest_rate = application.interest_rate,
        term_months = application.term_months,
        monthly_payment = application.monthly_payment,
        total_payable = totalPayable,
        total_interest = totalInterest,
        remaining_balance = application.amount,
        payments_made = 0,
        next_payment_date = os.date('%Y-%m-%d', os.time() + (30 * 24 * 3600)), -- 30 dias
        status = "active",
        created_at = os.time(),
        guarantor_citizenid = application.guarantor_citizenid,
        collateral = {
            type = application.collateral_type,
            value = application.collateral_value
        }
    }
    
    -- Salvar empréstimo na base de dados
    MySQL.insert('INSERT INTO pt_loans (loan_id, citizenid, loan_data, created_at, status) VALUES (?, ?, ?, ?, ?)', {
        loanId,
        citizenid,
        json.encode(loan),
        os.date('%Y-%m-%d %H:%M:%S'),
        'active'
    })
    
    -- Creditar valor na conta
    Player.Functions.AddMoney('bank', netAmount, 'loan-approval')
    
    -- Melhorar credit score por aprovação
    LoanSystem.UpdatePlayerCreditScore(citizenid, 15, "Empréstimo aprovado")
    
    TriggerClientEvent('QBCore:Notify', playerId, 
        string.format("✅ Empréstimo aprovado!\n💰 Valor creditado: €%.2f\n📅 Prestação: €%.2f/mês", 
        netAmount, application.monthly_payment), 
        "success", 15000)
    
    -- Notificar sobre primeira prestação
    TriggerClientEvent('QBCore:Notify', playerId, 
        string.format("📅 Primeira prestação vence em 30 dias: €%.2f", application.monthly_payment), 
        "primary", 10000)
end

-- Exports
exports('SubmitLoanApplication', LoanSystem.SubmitLoanApplication)
exports('GetCreditScore', LoanSystem.GetCreditScore)
exports('AnalyzeLoanEligibility', LoanSystem.AnalyzeLoanEligibility)
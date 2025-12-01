local function waitForCore()
    local RP = _G.RP_CORE
    while not RP do
        Wait(100)
        RP = _G.RP_CORE
    end
    return RP
end

local function roundCurrency(amount)
    if amount >= 0 then
        return math.floor(amount + 0.5)
    else
        return -math.floor(math.abs(amount) + 0.5)
    end
end

local function formatCurrency(amount)
    return string.format('%.0f', roundCurrency(amount))
end

local function calculateIRS(amount, config)
    if amount <= 0 or not config or not config.brackets then
        return 0, 0
    end

    local tax = 0
    local previousLimit = 0

    for _, bracket in ipairs(config.brackets) do
        local limit = bracket.upTo or math.huge
        local rate = bracket.rate or 0

        local taxable = math.min(amount, limit) - previousLimit
        if taxable > 0 then
            tax = tax + taxable * rate
        end

        previousLimit = limit
        if amount <= limit then
            break
        end
    end

    local solidarity = 0
    if config.solidarityThreshold and config.solidarityRate then
        local threshold = config.solidarityThreshold
        if amount > threshold then
            solidarity = (amount - threshold) * config.solidarityRate
            tax = tax + solidarity
        end
    end

    return roundCurrency(tax), roundCurrency(solidarity)
end

local function calculateAllowances(job)
    if not job or not job.allowances then
        return 0, 0
    end

    local taxable, nonTaxable = 0, 0
    for _, allowance in ipairs(job.allowances) do
        local value = allowance.amount or 0
        if allowance.taxable == false then
            nonTaxable = nonTaxable + value
        else
            taxable = taxable + value
        end
    end

    return taxable, nonTaxable
end

CreateThread(function()
    local RP = waitForCore()
    local economyConfig = RP.config.Economy or {}
    local interval = (economyConfig.PaycheckIntervalMinutes or 10) * 60 * 1000

    while true do
        Wait(interval)

        for src, player in pairs(RP.players) do
            if player then
                local job = RP.config.Jobs[player.job]

                if player.firstname and job then
                    local taxableAllowances, nonTaxableAllowances = calculateAllowances(job)
                    local gross = (job.salary or 0) + taxableAllowances

                    local irs, solidarity = calculateIRS(gross, economyConfig.IRS)
                    local socialSecurityRate = (economyConfig.SocialSecurity and economyConfig.SocialSecurity.employeeRate) or 0
                    local employerRate = (economyConfig.SocialSecurity and economyConfig.SocialSecurity.employerRate) or 0
                    local unemploymentRate = (economyConfig.SocialSecurity and economyConfig.SocialSecurity.unemploymentRate) or 0

                    local socialSecurity = roundCurrency(gross * socialSecurityRate)
                    local employerSocialSecurity = roundCurrency(gross * employerRate)
                    local unemploymentFund = roundCurrency(gross * unemploymentRate)

                    local municipalRate = economyConfig.MunicipalTaxRate or 0
                    local municipalTax = roundCurrency(gross * municipalRate)

                    local netSalary = gross - irs - socialSecurity - municipalTax
                    if netSalary < 0 then
                        netSalary = 0
                    end

                    local totalDeposit = netSalary + nonTaxableAllowances

                    if totalDeposit > 0 then
                        RP.addMoney(src, totalDeposit, 'bank', { notify = false })
                    end

                    if irs > 0 then
                        RP.adjustLedger('treasury', irs)
                    end

                    if solidarity > 0 then
                        TriggerClientEvent('rp_core:notify', src, _U('solidarity_tax', formatCurrency(solidarity)), 'warning')
                    end

                    if socialSecurity > 0 then
                        RP.adjustLedger('socialSecurity', socialSecurity + math.max(employerSocialSecurity, 0))
                    end

                    if unemploymentFund > 0 then
                        RP.adjustLedger('unemploymentFund', unemploymentFund)
                    end

                    if municipalTax > 0 then
                        RP.adjustLedger('municipal', municipalTax)
                    end

                    TriggerClientEvent(
                        'rp_core:notify',
                        src,
                        _U(
                            'paycheck_summary',
                            job.label,
                            formatCurrency(gross),
                            formatCurrency(irs),
                            formatCurrency(socialSecurity),
                            formatCurrency(municipalTax),
                            formatCurrency(netSalary)
                        ),
                        'success'
                    )

                    if nonTaxableAllowances > 0 then
                        TriggerClientEvent(
                            'rp_core:notify',
                            src,
                            _U('allowance_summary', formatCurrency(nonTaxableAllowances), formatCurrency(totalDeposit)),
                            'info'
                        )
                    end
                else
                    TriggerClientEvent('rp_core:notify', src, _U('salary_suspended'), 'warning')
                end
            end
        end
    end
end)

CreateThread(function()
    local RP = waitForCore()
    local interestConfig = RP.config.Economy and RP.config.Economy.Interest
    if not interestConfig then
        return
    end

    local interval = (interestConfig.intervalMinutes or 30) * 60 * 1000

    while true do
        Wait(interval)

        for src, player in pairs(RP.players) do
            if player and player.bank and player.bank > 0 then
                local baseInterest = roundCurrency(player.bank * (interestConfig.baseRate or 0))
                local bonus = 0

                if interestConfig.minimumBalanceForBonus and player.bank >= interestConfig.minimumBalanceForBonus then
                    bonus = roundCurrency(player.bank * (interestConfig.savingsBonusRate or 0))
                end

                local totalInterest = baseInterest + bonus

                if totalInterest > 0 then
                    RP.addMoney(src, totalInterest, 'bank', { notify = false })
                    TriggerClientEvent('rp_core:notify', src, _U('interest_received', formatCurrency(totalInterest)), 'success')

                    if bonus > 0 then
                        TriggerClientEvent(
                            'rp_core:notify',
                            src,
                            _U(
                                'interest_bonus_received',
                                formatCurrency(interestConfig.minimumBalanceForBonus or 0),
                                formatCurrency(bonus)
                            ),
                            'info'
                        )
                    end

                    RP.adjustLedger('bankReserves', -totalInterest)
                end
            end
        end
    end
end)

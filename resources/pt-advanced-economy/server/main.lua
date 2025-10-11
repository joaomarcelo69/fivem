-- 🇵🇹 Advanced Portuguese Economy System
-- Realistic Portuguese economic simulation with real data

local QBCore = exports['qb-core']:GetCoreObject()

-- Portuguese Economic Data (based on real statistics)
local PortugueseEconomy = {
    -- Real Portuguese minimum wage and average salaries
    salaries = {
        minimum_wage = 760, -- €760 (2024)
        average_wage = 1200,
        sectors = {
            public_sector = 1800,
            private_sector = 1100,
            tourism = 900,
            agriculture = 650,
            technology = 2500,
            healthcare = 1600,
            education = 1400,
            construction = 800
        }
    },
    
    -- Real Portuguese taxes and costs
    taxes = {
        irs = {
            brackets = {
                {min = 0, max = 7703, rate = 0.145},
                {min = 7703, max = 11623, rate = 0.23},
                {min = 11623, max = 16472, rate = 0.285},
                {min = 16472, max = 21321, rate = 0.35},
                {min = 21321, max = 27146, rate = 0.37},
                {min = 27146, max = 999999, rate = 0.45}
            }
        },
        iva = {
            normal = 0.23, -- 23%
            reduced = 0.13, -- 13%
            minimal = 0.06 -- 6%
        },
        social_security = 0.11 -- 11%
    },
    
    -- Real Portuguese product prices
    prices = {
        food = {
            pao = {price = 0.8, category = "basic"},
            leite = {price = 0.9, category = "basic"},
            cafe = {price = 0.7, category = "basic"},
            francesinha = {price = 8.5, category = "restaurant"},
            bacalhau = {price = 12.0, category = "premium"},
            sardinha = {price = 1.5, category = "basic"},
            pasteis_nata = {price = 1.2, category = "basic"},
            bifana = {price = 2.5, category = "basic"},
            caldo_verde = {price = 3.5, category = "restaurant"},
            vinho_verde = {price = 3.0, category = "alcohol"}
        },
        housing = {
            apartment_t1_lisbon = {price = 1200, category = "rent"},
            apartment_t2_porto = {price = 800, category = "rent"},
            house_t3_coimbra = {price = 600, category = "rent"},
            apartment_t1_purchase_lisbon = {price = 300000, category = "purchase"},
            house_t4_purchase_braga = {price = 180000, category = "purchase"}
        },
        transport = {
            metro_lisbon = {price = 1.5, category = "public"},
            bus_porto = {price = 1.2, category = "public"},
            train_intercity = {price = 15.0, category = "public"},
            gasoline = {price = 1.6, category = "fuel"},
            diesel = {price = 1.5, category = "fuel"},
            toll_a1 = {price = 12.5, category = "toll"}
        },
        utilities = {
            electricity = {price = 0.22, category = "per_kwh"},
            water = {price = 2.5, category = "per_m3"},
            gas = {price = 0.8, category = "per_m3"},
            internet = {price = 35.0, category = "monthly"},
            mobile = {price = 20.0, category = "monthly"}
        }
    },
    
    -- Portuguese banking system
    banking = {
        banks = {
            {name = "Caixa Geral de Depósitos", code = "CGD", iban_prefix = "0035"},
            {name = "Millennium BCP", code = "BCP", iban_prefix = "0033"},
            {name = "Santander Totta", code = "ST", iban_prefix = "0018"},
            {name = "Novo Banco", code = "NB", iban_prefix = "0007"},
            {name = "Crédito Agrícola", code = "CA", iban_prefix = "0045"}
        },
        services = {
            account_maintenance = 5.0, -- monthly
            transfer_fee = 0.5,
            card_fee = 12.0, -- yearly
            loan_interest = {
                personal = 0.08, -- 8%
                mortgage = 0.035, -- 3.5%
                business = 0.06 -- 6%
            }
        }
    },
    
    -- Real estate market data
    real_estate = {
        regions = {
            lisboa = {
                multiplier = 1.8,
                appreciation = 0.05, -- 5% yearly
                rental_yield = 0.04 -- 4%
            },
            porto = {
                multiplier = 1.2,
                appreciation = 0.07,
                rental_yield = 0.05
            },
            coimbra = {
                multiplier = 0.8,
                appreciation = 0.04,
                rental_yield = 0.06
            },
            braga = {
                multiplier = 0.7,
                appreciation = 0.06,
                rental_yield = 0.07
            },
            faro = {
                multiplier = 1.5,
                appreciation = 0.08,
                rental_yield = 0.04
            }
        }
    },
    
    -- Portuguese stock market simulation
    stock_market = {
        psi20_companies = {
            {symbol = "EDP", name = "EDP - Energias de Portugal", sector = "utilities"},
            {symbol = "GALP", name = "Galp Energia", sector = "energy"},
            {symbol = "JMT", name = "Jerónimo Martins", sector = "retail"},
            {symbol = "NOS", name = "NOS", sector = "telecommunications"},
            {symbol = "BCP", name = "Banco Comercial Português", sector = "banking"},
            {symbol = "SEM", name = "Semapa", sector = "pulp_paper"},
            {symbol = "SON", name = "Sonae", sector = "retail"},
            {symbol = "REN", name = "REN", sector = "utilities"}
        }
    }
}

-- Advanced Banking System
local BankingSystem = {}

function BankingSystem.CreatePortugueseAccount(playerId, bankChoice)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    local bank = PortugueseEconomy.banking.banks[bankChoice] or PortugueseEconomy.banking.banks[1]
    
    -- Generate Portuguese IBAN
    local iban = BankingSystem.GeneratePortugueseIBAN(bank.iban_prefix)
    
    local account = {
        iban = iban,
        bank_name = bank.name,
        bank_code = bank.code,
        balance = 1000, -- Starting bonus
        account_type = "particular",
        created_date = os.time(),
        monthly_fee = PortugueseEconomy.banking.services.account_maintenance,
        transactions = {}
    }
    
    -- Save to database
    MySQL.insert('INSERT INTO pt_bank_accounts (citizenid, iban, bank_name, balance, account_data) VALUES (?, ?, ?, ?, ?)', {
        Player.PlayerData.citizenid,
        iban,
        bank.name,
        account.balance,
        json.encode(account)
    })
    
    return account
end

function BankingSystem.GeneratePortugueseIBAN(bankPrefix)
    -- Portuguese IBAN format: PT50 BBBB SSSS SSSS SSSS SSSS S
    local accountNumber = ""
    for i = 1, 15 do
        accountNumber = accountNumber .. math.random(0, 9)
    end
    
    return "PT50" .. bankPrefix .. accountNumber
end

function BankingSystem.CalculateIRS(grossSalary)
    local taxes = PortugueseEconomy.taxes.irs.brackets
    local totalTax = 0
    local remainingSalary = grossSalary
    
    for _, bracket in ipairs(taxes) do
        if remainingSalary > 0 then
            local taxableAmount = math.min(remainingSalary, bracket.max - bracket.min)
            totalTax = totalTax + (taxableAmount * bracket.rate)
            remainingSalary = remainingSalary - taxableAmount
        end
    end
    
    return totalTax
end

-- Advanced Job Market System
local JobMarket = {}

function JobMarket.GetRealisticSalary(job, experience)
    local baseSalary = PortugueseEconomy.salaries.sectors[job] or PortugueseEconomy.salaries.minimum_wage
    local experienceMultiplier = 1 + (experience * 0.05) -- 5% per year of experience
    
    return math.floor(baseSalary * experienceMultiplier)
end

function JobMarket.CreateJobContract(playerId, jobData)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    local grossSalary = JobMarket.GetRealisticSalary(jobData.sector, jobData.experience or 0)
    local irsTax = BankingSystem.CalculateIRS(grossSalary)
    local socialSecurityTax = grossSalary * PortugueseEconomy.taxes.social_security
    local netSalary = grossSalary - irsTax - socialSecurityTax
    
    local contract = {
        job_title = jobData.title,
        company = jobData.company,
        sector = jobData.sector,
        gross_salary = grossSalary,
        net_salary = netSalary,
        irs_tax = irsTax,
        social_security = socialSecurityTax,
        contract_type = jobData.type or "permanent",
        start_date = os.time(),
        working_hours = jobData.hours or 8,
        vacation_days = 25, -- Portuguese legal minimum
        benefits = jobData.benefits or {}
    }
    
    -- Save contract to database
    MySQL.insert('INSERT INTO pt_job_contracts (citizenid, contract_data, created_at) VALUES (?, ?, ?)', {
        Player.PlayerData.citizenid,
        json.encode(contract),
        os.date('%Y-%m-%d %H:%M:%S')
    })
    
    TriggerClientEvent('QBCore:Notify', playerId, 
        string.format("📋 Contrato assinado! Salário líquido: €%.2f/mês", netSalary), 
        "success", 8000)
    
    return contract
end

-- Portuguese Stock Market Simulation
local StockMarket = {}
StockMarket.current_prices = {}

function StockMarket.InitializePSI20()
    for _, company in ipairs(PortugueseEconomy.stock_market.psi20_companies) do
        StockMarket.current_prices[company.symbol] = {
            price = math.random(10, 100) + math.random(),
            previous_price = 0,
            volume = math.random(1000, 50000),
            last_update = os.time()
        }
    end
end

function StockMarket.UpdatePrices()
    for symbol, data in pairs(StockMarket.current_prices) do
        data.previous_price = data.price
        
        -- Realistic price movement (-5% to +5%)
        local change = (math.random() - 0.5) * 0.1
        data.price = math.max(0.1, data.price * (1 + change))
        data.volume = math.random(1000, 50000)
        data.last_update = os.time()
    end
    
    -- Broadcast to all players
    TriggerClientEvent('pt-economy:stockUpdate', -1, StockMarket.current_prices)
end

-- Real Estate System
local RealEstate = {}

function RealEstate.CalculatePropertyValue(property, region)
    local baseValue = property.base_price
    local regionData = PortugueseEconomy.real_estate.regions[region]
    
    if regionData then
        baseValue = baseValue * regionData.multiplier
        
        -- Apply appreciation over time
        local monthsOwned = property.months_owned or 0
        local appreciation = (regionData.appreciation / 12) * monthsOwned
        baseValue = baseValue * (1 + appreciation)
    end
    
    return math.floor(baseValue)
end

function RealEstate.CalculateRentalIncome(property, region)
    local propertyValue = RealEstate.CalculatePropertyValue(property, region)
    local regionData = PortugueseEconomy.real_estate.regions[region]
    
    if regionData then
        return math.floor((propertyValue * regionData.rental_yield) / 12)
    end
    
    return 0
end

-- Portuguese Insurance System
local InsuranceSystem = {}

function InsuranceSystem.CreateHealthInsurance(playerId, plan)
    local plans = {
        basic = {premium = 30, coverage = 0.7, name = "Plano Básico"},
        premium = {premium = 60, coverage = 0.9, name = "Plano Premium"},
        family = {premium = 100, coverage = 0.85, name = "Plano Familiar"}
    }
    
    local selectedPlan = plans[plan] or plans.basic
    
    local insurance = {
        type = "health",
        plan_name = selectedPlan.name,
        monthly_premium = selectedPlan.premium,
        coverage_percentage = selectedPlan.coverage,
        start_date = os.time(),
        status = "active"
    }
    
    return insurance
end

-- Export functions
exports('CreateBankAccount', BankingSystem.CreatePortugueseAccount)
exports('CreateJobContract', JobMarket.CreateJobContract)
exports('GetStockPrices', function() return StockMarket.current_prices end)
exports('CalculatePropertyValue', RealEstate.CalculatePropertyValue)
exports('CreateInsurance', InsuranceSystem.CreateHealthInsurance)

-- Initialize economic systems
CreateThread(function()
    print("🇵🇹 Sistema Económico Português Avançado carregado!")
    
    -- Initialize stock market
    StockMarket.InitializePSI20()
    
    -- Update stock prices every 30 seconds
    while true do
        Wait(30000)
        StockMarket.UpdatePrices()
    end
end)

-- Register database events
RegisterNetEvent('pt-economy:requestBankAccount', function(bankChoice)
    local src = source
    BankingSystem.CreatePortugueseAccount(src, bankChoice)
end)

RegisterNetEvent('pt-economy:requestJobContract', function(jobData)
    local src = source
    JobMarket.CreateJobContract(src, jobData)
end)
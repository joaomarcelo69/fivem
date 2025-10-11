Config = {}

-- Sistema de Empréstimos Português Realista
Config.LoanSystem = {
    -- Bancos portugueses com diferentes critérios
    banks = {
        {
            name = "Caixa Geral de Depósitos",
            code = "CGD",
            requirements = {
                min_salary = 600,      -- Salário mínimo nacional
                min_credit_score = 300,
                max_debt_ratio = 0.35  -- 35% do salário
            },
            interest_rates = {
                personal = 0.085,      -- 8.5%
                mortgage = 0.038,      -- 3.8% (Euribor + spread)
                business = 0.065,      -- 6.5%
                vehicle = 0.055        -- 5.5%
            },
            max_amounts = {
                personal = 50000,      -- €50k
                mortgage = 500000,     -- €500k
                business = 200000,     -- €200k
                vehicle = 80000        -- €80k
            }
        },
        {
            name = "Millennium BCP",
            code = "BCP",
            requirements = {
                min_salary = 650,
                min_credit_score = 350,
                max_debt_ratio = 0.33
            },
            interest_rates = {
                personal = 0.079,
                mortgage = 0.035,
                business = 0.062,
                vehicle = 0.052
            },
            max_amounts = {
                personal = 60000,
                mortgage = 600000,
                business = 250000,
                vehicle = 100000
            }
        },
        {
            name = "Santander Totta",
            code = "ST",
            requirements = {
                min_salary = 700,
                min_credit_score = 400,
                max_debt_ratio = 0.30
            },
            interest_rates = {
                personal = 0.075,
                mortgage = 0.032,
                business = 0.058,
                vehicle = 0.048
            },
            max_amounts = {
                personal = 75000,
                mortgage = 750000,
                business = 300000,
                vehicle = 120000
            }
        },
        {
            name = "Novo Banco",
            code = "NB",
            requirements = {
                min_salary = 680,
                min_credit_score = 320,
                max_debt_ratio = 0.37
            },
            interest_rates = {
                personal = 0.082,
                mortgage = 0.040,
                business = 0.068,
                vehicle = 0.058
            },
            max_amounts = {
                personal = 55000,
                mortgage = 550000,
                business = 220000,
                vehicle = 90000
            }
        },
        {
            name = "Crédito Agrícola",
            code = "CA",
            requirements = {
                min_salary = 580,
                min_credit_score = 280,
                max_debt_ratio = 0.40
            },
            interest_rates = {
                personal = 0.089,
                mortgage = 0.042,
                business = 0.070,
                vehicle = 0.060
            },
            max_amounts = {
                personal = 45000,
                mortgage = 450000,
                business = 180000,
                vehicle = 75000
            }
        }
    },

    -- Tipos de empréstimo
    loan_types = {
        personal = {
            name = "Crédito Pessoal",
            description = "Para necessidades pessoais e consolidação de dívidas",
            min_amount = 1000,
            max_term = 84,        -- 7 anos
            requires_guarantor = false,
            processing_fee = 150,
            documentation = {"cc", "nif", "iban", "salary_slip", "irs"}
        },
        mortgage = {
            name = "Crédito Habitação",
            description = "Para compra de casa própria permanente",
            min_amount = 30000,
            max_term = 480,       -- 40 anos
            requires_guarantor = true,
            processing_fee = 500,
            ltv_max = 0.90,       -- 90% do valor da casa
            documentation = {"cc", "nif", "iban", "salary_slip", "irs", "property_valuation", "insurance"}
        },
        business = {
            name = "Crédito Empresarial",
            description = "Para investimento e capital de giro empresarial",
            min_amount = 5000,
            max_term = 120,       -- 10 anos
            requires_guarantor = true,
            processing_fee = 300,
            documentation = {"cc", "nif", "iban", "business_plan", "financial_statements", "tax_clearance"}
        },
        vehicle = {
            name = "Crédito Automóvel",
            description = "Para compra de veículos novos e usados",
            min_amount = 5000,
            max_term = 96,        -- 8 anos
            requires_guarantor = false,
            processing_fee = 200,
            ltv_max = 0.95,       -- 95% do valor do carro
            documentation = {"cc", "nif", "iban", "salary_slip", "vehicle_documents"}
        }
    },

    -- Sistema de Credit Score português
    credit_score = {
        ranges = {
            {min = 0, max = 299, rating = "Muito Fraco", color = "red"},
            {min = 300, max = 499, rating = "Fraco", color = "orange"},
            {min = 500, max = 649, rating = "Razoável", color = "yellow"},
            {min = 650, max = 749, rating = "Bom", color = "lightgreen"},
            {min = 750, max = 850, rating = "Excelente", color = "green"}
        },
        factors = {
            payment_history = 0.35,     -- 35%
            debt_utilization = 0.30,    -- 30%
            credit_age = 0.15,          -- 15%
            credit_mix = 0.10,          -- 10%
            new_credit = 0.10           -- 10%
        },
        starting_score = 650            -- Score inicial
    },

    -- Taxas e comissões
    fees = {
        early_repayment = 0.005,        -- 0.5% do capital em dívida
        late_payment = 25,              -- €25 por atraso
        restructuring = 250,            -- €250 para reestruturação
        analysis = 100,                 -- €100 análise de crédito
        insurance_mandatory = {
            life = 0.0015,              -- 0.15% do empréstimo/ano
            disability = 0.0008,        -- 0.08% do empréstimo/ano
            unemployment = 0.0012       -- 0.12% do empréstimo/ano
        }
    },

    -- Sistema de garantias
    guarantees = {
        types = {
            personal = "Fiador Pessoal",
            real_estate = "Hipoteca Imobiliária",
            vehicle = "Penhor Automóvel",
            deposit = "Depósito Caução"
        },
        requirements = {
            guarantor_min_salary = 800,
            guarantor_max_debt_ratio = 0.25,
            property_min_value = 50000
        }
    }
}

-- Localizações dos bancos no mapa
Config.BankLocations = {
    {
        name = "Caixa Geral de Depósitos - Sede",
        coords = vector3(236.22, 217.84, 106.29),
        bank_code = "CGD",
        blip = {sprite = 108, color = 2, scale = 0.8}
    },
    {
        name = "Millennium BCP - Portela",
        coords = vector3(-112.22, 6469.01, 31.63),
        bank_code = "BCP",
        blip = {sprite = 108, color = 3, scale = 0.8}
    },
    {
        name = "Santander Totta - Centro",
        coords = vector3(-1212.98, -330.84, 37.79),
        bank_code = "ST",
        blip = {sprite = 108, color = 1, scale = 0.8}
    },
    {
        name = "Novo Banco - Vinewood",
        coords = vector3(314.16, -278.76, 54.17),
        bank_code = "NB",
        blip = {sprite = 108, color = 5, scale = 0.8}
    },
    {
        name = "Crédito Agrícola - Sandy Shores",
        coords = vector3(1175.07, 2706.64, 38.09),
        bank_code = "CA",
        blip = {sprite = 108, color = 6, scale = 0.8}
    }
}

-- Configurações do sistema
Config.SystemSettings = {
    max_active_loans = 3,               -- Máximo de empréstimos ativos por jogador
    min_age = 18,                       -- Idade mínima
    max_age = 65,                       -- Idade máxima para novos empréstimos
    payment_day = 1,                    -- Dia do mês para pagamentos
    grace_period = 7,                   -- Dias de tolerância para pagamento
    blacklist_after_defaults = 3,      -- Falhas consecutivas para blacklist
    approval_time = {
        personal = 300,                 -- 5 minutos
        vehicle = 600,                  -- 10 minutos
        business = 1800,                -- 30 minutos
        mortgage = 3600                 -- 1 hora
    }
}

-- Mensagens do sistema
Config.Messages = {
    application_submitted = "📋 Pedido de empréstimo submetido! Análise em curso...",
    approved = "✅ Empréstimo aprovado! Valor creditado na sua conta.",
    rejected = "❌ Pedido rejeitado. Verifique os critérios e tente novamente.",
    payment_due = "💰 Prestação de empréstimo vence amanhã: €%s",
    payment_overdue = "⚠️ Prestação em atraso! Regularize para evitar penalizações.",
    loan_paid_off = "🎉 Empréstimo liquidado com sucesso! Parabéns!",
    insufficient_funds = "💳 Saldo insuficiente para pagamento da prestação.",
    credit_score_updated = "📊 Score de crédito atualizado: %d pontos (%s)"
}
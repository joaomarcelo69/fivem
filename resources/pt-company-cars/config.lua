-- 🇵🇹 Portuguese Company Car Configuration
-- Configuração realista para carros de empresa portugueses

Config = {}

-- Portuguese company hierarchy levels
Config.HierarchyLevels = {
    "entry_level",      -- €1000+ - Up!, Citigo, Panda
    "junior_professional", -- €1400+ - Polo, Fiesta, Civic
    "senior_professional", -- €1800+ - Golf, Focus, Corolla  
    "manager",          -- €2200+ - BMW 3, Audi A4, Volvo V60
    "director",         -- €3000+ - BMW 5, Mercedes E, Audi Q5
    "ceo"               -- €4000+ - BMW 7, Mercedes AMG, Lexus
}

-- Realistic Portuguese salaries by job
Config.JobSalaries = {
    -- Healthcare (Saúde)
    ["ambulance"] = {
        ["Paramédico"] = 900,
        ["Enfermeiro"] = 1200,
        ["Médico Interno"] = 1800,
        ["Médico Especialista"] = 2500,
        ["Chefe de Serviço"] = 3200,
        ["Diretor Clínico"] = 4500
    },
    
    -- Law Enforcement (Forças de Segurança)
    ["police"] = {
        ["Agente"] = 850,
        ["Agente Principal"] = 1100,
        ["Subcomissário"] = 1600,
        ["Comissário"] = 2200,
        ["Superintendente"] = 3000,
        ["Comandante"] = 4000
    },
    
    -- Education (Educação)
    ["teacher"] = {
        ["Professor"] = 1100,
        ["Professor Coordenador"] = 1400,
        ["Subdiretor"] = 1800,
        ["Diretor"] = 2200,
        ["Diretor de Agrupamento"] = 2800,
        ["Reitor"] = 4200
    },
    
    -- Business (Negócios)
    ["business"] = {
        ["Assistente"] = 760,
        ["Técnico"] = 1000,
        ["Especialista"] = 1400,
        ["Coordenador"] = 1800,
        ["Gestor"] = 2500,
        ["Diretor"] = 3500,
        ["CEO"] = 5000
    }
}

-- Vehicle restrictions by class
Config.VehicleRestrictions = {
    basic = {
        max_speed = 120,
        personal_use = false,
        weekend_use = false,
        family_use = false,
        fuel_card = false
    },
    
    economy = {
        max_speed = 130,
        personal_use = false,
        weekend_use = true,
        family_use = false,
        fuel_card = true
    },
    
    standard = {
        max_speed = 140,
        personal_use = true,
        weekend_use = true,
        family_use = false,
        fuel_card = true
    },
    
    business = {
        max_speed = 150,
        personal_use = true,
        weekend_use = true,
        family_use = true,
        fuel_card = true
    },
    
    executive = {
        max_speed = 160,
        personal_use = true,
        weekend_use = true,
        family_use = true,
        fuel_card = true,
        vip_parking = true
    },
    
    luxury = {
        max_speed = 200,
        personal_use = true,
        weekend_use = true,
        family_use = true,
        fuel_card = true,
        vip_parking = true,
        chauffeur_available = true
    }
}

-- Portuguese tax implications for company cars
Config.TaxImplications = {
    basic = {benefit_percentage = 0.5, monthly_tax = 15},
    economy = {benefit_percentage = 1.0, monthly_tax = 25},
    standard = {benefit_percentage = 1.5, monthly_tax = 40},
    business = {benefit_percentage = 2.0, monthly_tax = 60},
    executive = {benefit_percentage = 2.5, monthly_tax = 85},
    luxury = {benefit_percentage = 3.0, monthly_tax = 120}
}

-- Company parking locations
Config.CompanyParkings = {
    {
        label = "Hospital Central",
        coords = vector3(294.05, -1448.07, 29.97),
        heading = 142.0,
        restricted_to = {"health"},
        vip_spots = 5
    },
    {
        label = "Esquadra LSPD",
        coords = vector3(438.86, -1017.25, 27.76),
        heading = 90.0,
        restricted_to = {"police"},
        vip_spots = 3
    },
    {
        label = "Centro Empresarial",
        coords = vector3(-1368.95, -503.65, 33.15),
        heading = 210.0,
        restricted_to = {"business"},
        vip_spots = 8
    }
}

-- Spawn locations for company cars
Config.SpawnLocations = {
    {coords = vector3(215.06, -808.42, 30.79), heading = 160.0},
    {coords = vector3(213.53, -804.96, 30.79), heading = 160.0},
    {coords = vector3(212.00, -801.50, 30.79), heading = 160.0},
    {coords = vector3(210.47, -798.04, 30.79), heading = 160.0}
}

-- Fuel stations with company accounts
Config.FuelStations = {
    {
        label = "Galp",
        coords = vector3(49.42, 2778.79, 58.04),
        company_discount = 0.15 -- 15% discount
    },
    {
        label = "BP",
        coords = vector3(263.89, 2606.46, 44.98),
        company_discount = 0.10 -- 10% discount
    },
    {
        label = "Repsol",
        coords = vector3(1039.96, 2671.13, 39.55),
        company_discount = 0.12 -- 12% discount
    }
}

-- Service and maintenance
Config.ServiceCenters = {
    {
        label = "Oficina Central",
        coords = vector3(-356.69, -133.01, 38.7),
        services = {"repair", "tune", "wash"},
        company_rates = true
    },
    {
        label = "Auto Reparações",
        coords = vector3(731.71, -1088.73, 22.17),
        services = {"repair", "wash"},
        company_rates = false
    }
}

-- Notification messages in Portuguese
Config.Messages = {
    not_eligible = "❌ Não tem direito a carro de empresa",
    car_assigned = "🚗 Carro de empresa atribuído com sucesso!",
    car_spawned = "✅ Carro spawned no parque empresarial",
    car_returned = "📦 Carro devolvido à empresa",
    insufficient_grade = "❌ Cargo insuficiente para este veículo",
    already_has_car = "⚠️ Já tem um carro de empresa atribuído",
    car_damaged = "🔧 Carro danificado - contacte a manutenção",
    fuel_low = "⛽ Combustível baixo - dirija-se a um posto",
    outside_hours = "⏰ Carro apenas disponível em horário laboral",
    personal_use_denied = "❌ Uso pessoal não autorizado para este veículo"
}

-- Working hours for car access
Config.WorkingHours = {
    start = 7, -- 07:00
    end = 19,  -- 19:00
    weekend_access = {
        ["entry_level"] = false,
        ["junior_professional"] = false,
        ["senior_professional"] = true,
        ["manager"] = true,
        ["director"] = true,
        ["ceo"] = true
    }
}
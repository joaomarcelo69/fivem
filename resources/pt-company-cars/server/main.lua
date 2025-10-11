-- 🇵🇹 Realistic Portuguese Company Car System
-- Based on real Portuguese corporate hierarchy and budgets

local QBCore = exports['qb-core']:GetCoreObject()

local CompanyCarSystem = {
    -- Portuguese company car hierarchy (realistic)
    car_hierarchy = {
        -- Top Management (Direção Executiva)
        ceo = {
            name = "CEO/Presidente",
            salary_requirement = 4000,
            cars = {
                "bmw7", "mercedesamg", "lexusls", "audirs7"
            },
            fuel_allowance = 500, -- monthly
            insurance_premium = true,
            maintenance_covered = true
        },
        
        -- Senior Management (Direção Superior)
        director = {
            name = "Diretor/Vice-Presidente", 
            salary_requirement = 3000,
            cars = {
                "bmw5", "mercedeseclass", "audiq5", "volvoxc60"
            },
            fuel_allowance = 400,
            insurance_premium = true,
            maintenance_covered = true
        },
        
        -- Middle Management (Quadros Superiores)
        manager = {
            name = "Gestor/Chefe de Departamento",
            salary_requirement = 2200,
            cars = {
                "bmw3", "mercedesbclass", "audia4", "volvov60"
            },
            fuel_allowance = 300,
            insurance_premium = true,
            maintenance_covered = false
        },
        
        -- Senior Professionals (Quadros Médios)
        senior_professional = {
            name = "Técnico Superior/Coordenador",
            salary_requirement = 1800,
            cars = {
                "golf", "focus", "civicsedan", "corolla"
            },
            fuel_allowance = 200,
            insurance_premium = false,
            maintenance_covered = false
        },
        
        -- Junior Professionals (Técnicos)
        junior_professional = {
            name = "Técnico/Especialista",
            salary_requirement = 1400,
            cars = {
                "polo", "fiesta", "civic", "corsa"
            },
            fuel_allowance = 150,
            insurance_premium = false,
            maintenance_covered = false
        },
        
        -- Entry Level (Colaboradores)
        entry_level = {
            name = "Colaborador/Assistente",
            salary_requirement = 1000,
            cars = {
                "up", "citigo", "panda", "c1"
            },
            fuel_allowance = 100,
            insurance_premium = false,
            maintenance_covered = false
        }
    },
    
    -- Sector-specific car policies
    sector_policies = {
        health = {
            name = "Setor da Saúde",
            special_requirements = {
                director_medico = {
                    title = "Diretor Clínico",
                    cars = {"volvosuv", "bmwx3", "audia6"}, -- Professional but practical
                    priority_parking = true,
                    emergency_use = true
                },
                chefe_servico = {
                    title = "Chefe de Serviço",
                    cars = {"volvov40", "bmw1", "audia3"},
                    emergency_use = true
                },
                medico_especialista = {
                    title = "Médico Especialista",
                    cars = {"golf", "focus", "civicsedan"},
                    emergency_use = false
                }
            }
        },
        
        education = {
            name = "Ensino/Educação",
            special_requirements = {
                reitor = {
                    title = "Reitor",
                    cars = {"bmw5", "mercedeseclass", "volvoxc60"},
                    ceremonial_use = true
                },
                director_faculdade = {
                    title = "Diretor de Faculdade",
                    cars = {"bmw3", "audia4", "volvov60"}
                },
                professor_catedratico = {
                    title = "Professor Catedrático",
                    cars = {"golf", "focus", "corolla"}
                }
            }
        },
        
        police = {
            name = "Forças de Segurança",
            special_requirements = {
                comandante = {
                    title = "Comandante",
                    cars = {"bmwpolice", "mercedespolice", "volvosuv"},
                    official_use = true,
                    lights_sirens = true
                },
                comissario = {
                    title = "Comissário",
                    cars = {"bmw3police", "volvov60police"},
                    official_use = true
                },
                inspector = {
                    title = "Inspetor",
                    cars = {"golfpolice", "focuspolice"},
                    official_use = false
                }
            }
        },
        
        technology = {
            name = "Tecnologia/IT",
            special_requirements = {
                cto = {
                    title = "CTO/Diretor Tecnológico",
                    cars = {"tesla3", "bmwi4", "audie-tron"}, -- Tech companies love electric
                    charging_station = true
                },
                senior_developer = {
                    title = "Programador Sénior",
                    cars = {"golf", "civic", "leon"},
                    remote_work_allowance = true
                }
            }
        }
    },
    
    -- Portuguese company car brands/models mapping
    vehicle_models = {
        -- Luxury (CEO/Director level)
        bmw7 = {brand = "BMW", model = "Série 7", class = "luxury", monthly_cost = 800},
        mercedesamg = {brand = "Mercedes", model = "AMG", class = "luxury", monthly_cost = 900},
        lexusls = {brand = "Lexus", model = "LS", class = "luxury", monthly_cost = 750},
        audirs7 = {brand = "Audi", model = "RS7", class = "luxury", monthly_cost = 850},
        
        -- Executive (Manager level)
        bmw5 = {brand = "BMW", model = "Série 5", class = "executive", monthly_cost = 600},
        mercedeseclass = {brand = "Mercedes", model = "Classe E", class = "executive", monthly_cost = 650},
        audiq5 = {brand = "Audi", model = "Q5", class = "executive", monthly_cost = 580},
        volvoxc60 = {brand = "Volvo", model = "XC60", class = "executive", monthly_cost = 570},
        
        -- Business (Professional level)
        bmw3 = {brand = "BMW", model = "Série 3", class = "business", monthly_cost = 450},
        mercedesbclass = {brand = "Mercedes", model = "Classe B", class = "business", monthly_cost = 420},
        audia4 = {brand = "Audi", model = "A4", class = "business", monthly_cost = 430},
        volvov60 = {brand = "Volvo", model = "V60", class = "business", monthly_cost = 400},
        
        -- Standard (Mid-level)
        golf = {brand = "Volkswagen", model = "Golf", class = "standard", monthly_cost = 300},
        focus = {brand = "Ford", model = "Focus", class = "standard", monthly_cost = 280},
        civicsedan = {brand = "Honda", model = "Civic", class = "standard", monthly_cost = 290},
        corolla = {brand = "Toyota", model = "Corolla", class = "standard", monthly_cost = 270},
        
        -- Economy (Junior level)
        polo = {brand = "Volkswagen", model = "Polo", class = "economy", monthly_cost = 200},
        fiesta = {brand = "Ford", model = "Fiesta", class = "economy", monthly_cost = 180},
        civic = {brand = "Honda", model = "Civic", class = "economy", monthly_cost = 190},
        corsa = {brand = "Opel", model = "Corsa", class = "economy", monthly_cost = 170},
        
        -- Basic (Entry level)
        up = {brand = "Volkswagen", model = "Up!", class = "basic", monthly_cost = 120},
        citigo = {brand = "Skoda", model = "Citigo", class = "basic", monthly_cost = 110},
        panda = {brand = "Fiat", model = "Panda", class = "basic", monthly_cost = 100},
        c1 = {brand = "Citroën", model = "C1", class = "basic", monthly_cost = 90}
    }
}

-- Determine player's car eligibility
function CompanyCarSystem.GetPlayerCarEligibility(playerId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    -- Get player's job and salary
    local job = Player.PlayerData.job
    local salary = GetPlayerSalary(Player.PlayerData.citizenid)
    local job_grade = job.grade.level
    local job_sector = GetJobSector(job.name)
    
    -- Determine hierarchy level based on salary and position
    local hierarchy_level = CompanyCarSystem.DetermineHierarchyLevel(salary, job_grade, job.name)
    
    -- Check for sector-specific requirements
    local sector_specific = CompanyCarSystem.CheckSectorSpecific(job_sector, job.name, job_grade)
    
    if sector_specific then
        return {
            eligible = true,
            level = hierarchy_level,
            cars = sector_specific.cars,
            benefits = CompanyCarSystem.car_hierarchy[hierarchy_level],
            sector_bonus = sector_specific,
            monthly_cost = CalculateCarCost(sector_specific.cars[1])
        }
    end
    
    if hierarchy_level then
        local car_level = CompanyCarSystem.car_hierarchy[hierarchy_level]
        return {
            eligible = true,
            level = hierarchy_level,
            cars = car_level.cars,
            benefits = car_level,
            monthly_cost = CalculateCarCost(car_level.cars[1])
        }
    end
    
    return {
        eligible = false,
        reason = string.format("Salário insuficiente (€%d) ou cargo inadequado", salary)
    }
end

function CompanyCarSystem.DetermineHierarchyLevel(salary, job_grade, job_name)
    -- CEO/President level (top positions)
    if salary >= 4000 or job_grade >= 10 or string.find(job_name:lower(), "ceo") or string.find(job_name:lower(), "presidente") then
        return "ceo"
    end
    
    -- Director level
    if salary >= 3000 or job_grade >= 8 or string.find(job_name:lower(), "diretor") then
        return "director"
    end
    
    -- Manager level
    if salary >= 2200 or job_grade >= 6 or string.find(job_name:lower(), "gestor") or string.find(job_name:lower(), "chefe") then
        return "manager"
    end
    
    -- Senior professional
    if salary >= 1800 or job_grade >= 4 or string.find(job_name:lower(), "senior") or string.find(job_name:lower(), "coordenador") then
        return "senior_professional"
    end
    
    -- Junior professional
    if salary >= 1400 or job_grade >= 2 or string.find(job_name:lower(), "tecnico") then
        return "junior_professional"
    end
    
    -- Entry level
    if salary >= 1000 or job_grade >= 0 then
        return "entry_level"
    end
    
    return nil
end

function CompanyCarSystem.CheckSectorSpecific(sector, job_name, job_grade)
    local sector_policy = CompanyCarSystem.sector_policies[sector]
    if not sector_policy then return nil end
    
    -- Check specific roles within sector
    for role_key, role_data in pairs(sector_policy.special_requirements) do
        if string.find(job_name:lower(), role_key) or 
           (role_key == "director_medico" and job_grade >= 9 and sector == "health") or
           (role_key == "reitor" and job_grade >= 10 and sector == "education") then
            return role_data
        end
    end
    
    return nil
end

-- Assign company car to player
function CompanyCarSystem.AssignCompanyCar(playerId, car_choice)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    local eligibility = CompanyCarSystem.GetPlayerCarEligibility(playerId)
    if not eligibility.eligible then
        TriggerClientEvent('QBCore:Notify', playerId, 
            "❌ Não tem direito a carro de empresa: " .. eligibility.reason, "error")
        return false
    end
    
    -- Validate car choice
    local valid_car = false
    for _, available_car in ipairs(eligibility.cars) do
        if available_car == car_choice then
            valid_car = true
            break
        end
    end
    
    if not valid_car then
        TriggerClientEvent('QBCore:Notify', playerId, 
            "❌ Esse carro não está disponível para o seu cargo!", "error")
        return false
    end
    
    local vehicle_data = CompanyCarSystem.vehicle_models[car_choice]
    if not vehicle_data then return false end
    
    -- Create company car record
    local company_car = {
        vehicle_model = car_choice,
        brand = vehicle_data.brand,
        model = vehicle_data.model,
        class = vehicle_data.class,
        monthly_cost = vehicle_data.monthly_cost,
        fuel_allowance = eligibility.benefits.fuel_allowance,
        insurance_premium = eligibility.benefits.insurance_premium,
        maintenance_covered = eligibility.benefits.maintenance_covered,
        assigned_date = os.time(),
        restrictions = {
            personal_use = eligibility.level == "ceo" or eligibility.level == "director",
            weekend_use = eligibility.level ~= "entry_level",
            family_use = eligibility.level == "ceo"
        }
    }
    
    -- Save to database
    MySQL.insert('INSERT INTO pt_company_cars (citizenid, car_data, created_at) VALUES (?, ?, ?)', {
        Player.PlayerData.citizenid,
        json.encode(company_car),
        os.date('%Y-%m-%d %H:%M:%S')
    })
    
    -- Spawn the vehicle
    local spawn_coords = GetPlayerCoords(playerId)
    local vehicle = CreateVehicle(GetHashKey(car_choice), spawn_coords.x + 5, spawn_coords.y, spawn_coords.z, 0.0, true, false)
    
    -- Configure company vehicle
    SetVehicleNumberPlateText(vehicle, "EMP" .. math.random(100, 999))
    SetVehicleFuelLevel(vehicle, 100.0)
    
    -- Add company decals/modifications based on level
    if eligibility.level == "ceo" or eligibility.level == "director" then
        -- Premium modifications
        SetVehicleModKit(vehicle, 0)
        SetVehicleMod(vehicle, 18, 2, false) -- Turbo
        SetVehicleMod(vehicle, 13, 2, false) -- Transmission
    end
    
    TriggerClientEvent('QBCore:Notify', playerId, 
        string.format("🚗 Carro de empresa atribuído!\n%s %s\n💰 Custo mensal: €%d\n⛽ Combustível: €%d/mês", 
            vehicle_data.brand, vehicle_data.model, vehicle_data.monthly_cost, eligibility.benefits.fuel_allowance), 
        "success", 10000)
    
    return company_car
end

-- Get available cars for player
function CompanyCarSystem.GetAvailableCars(playerId)
    local eligibility = CompanyCarSystem.GetPlayerCarEligibility(playerId)
    if not eligibility.eligible then
        return {}
    end
    
    local available_cars = {}
    for _, car_model in ipairs(eligibility.cars) do
        local vehicle_data = CompanyCarSystem.vehicle_models[car_model]
        if vehicle_data then
            table.insert(available_cars, {
                model = car_model,
                brand = vehicle_data.brand,
                name = vehicle_data.model,
                class = vehicle_data.class,
                monthly_cost = vehicle_data.monthly_cost,
                description = string.format("%s %s (€%d/mês)", 
                    vehicle_data.brand, vehicle_data.model, vehicle_data.monthly_cost)
            })
        end
    end
    
    return available_cars
end

-- Utility functions
function GetPlayerSalary(citizenid)
    local result = MySQL.query.await('SELECT * FROM pt_job_contracts WHERE citizenid = ? ORDER BY created_at DESC LIMIT 1', {
        citizenid
    })
    
    if result[1] then
        local contract_data = json.decode(result[1].contract_data)
        return contract_data.gross_salary or 760
    end
    
    return 760 -- Minimum wage fallback
end

function GetJobSector(job_name)
    local sector_map = {
        ambulance = "health",
        doctor = "health",
        police = "police",
        bcso = "police",
        mechanic = "technology",
        lawyer = "legal",
        realestate = "business",
        taxi = "transport",
        bus = "transport"
    }
    
    return sector_map[job_name] or "general"
end

function CalculateCarCost(car_model)
    local vehicle_data = CompanyCarSystem.vehicle_models[car_model]
    return vehicle_data and vehicle_data.monthly_cost or 0
end

-- Export functions
exports('GetPlayerCarEligibility', CompanyCarSystem.GetPlayerCarEligibility)
exports('AssignCompanyCar', CompanyCarSystem.AssignCompanyCar)
exports('GetAvailableCars', CompanyCarSystem.GetAvailableCars)

-- Register events
RegisterNetEvent('pt-company-cars:requestCar', function(car_choice)
    local src = source
    CompanyCarSystem.AssignCompanyCar(src, car_choice)
end)

RegisterNetEvent('pt-company-cars:getAvailable', function()
    local src = source
    local available = CompanyCarSystem.GetAvailableCars(src)
    TriggerClientEvent('pt-company-cars:showAvailable', src, available)
end)

-- Initialize system
CreateThread(function()
    print("🚗 Sistema Realista de Carros de Empresa carregado!")
    print("✅ Hierarquia portuguesa baseada em salários")
    print("✅ Carros adequados ao cargo")
    print("✅ Setores especializados (Saúde, Educação, Polícia)")
    print("✅ Custos mensais realistas")
end)
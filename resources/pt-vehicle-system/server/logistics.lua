-- 🇵🇹 Portuguese Logistics & Distribution System
-- Realistic truck delivery system for vehicle distribution

local QBCore = exports['qb-core']:GetCoreObject()

-- Logistics System
local LogisticsSystem = {
    -- Portuguese truck types and specifications
    truck_types = {
        pequeno = {
            name = "Camião Pequeno",
            model = "mule", 
            capacity = 3, -- vehicles
            fuel_consumption = 12, -- L/100km
            driver_license = "C1",
            daily_rental = 150
        },
        medio = {
            name = "Camião Médio",
            model = "pounder",
            capacity = 8, -- vehicles
            fuel_consumption = 18, -- L/100km
            driver_license = "C",
            daily_rental = 250
        },
        grande = {
            name = "Camião Grande",
            model = "phantom",
            capacity = 12, -- vehicles
            fuel_consumption = 25, -- L/100km
            driver_license = "C+E",
            driver_experience = 2, -- years
            daily_rental = 400
        },
        cegonha = {
            name = "Cegonha (Porta-Carros)",
            model = "cargobob", -- Placeholder
            capacity = 6, -- vehicles
            fuel_consumption = 22, -- L/100km
            driver_license = "C+E",
            driver_experience = 3, -- years
            daily_rental = 500,
            specialized = true
        }
    },

    -- Portuguese logistics companies (real ones)
    logistics_companies = {
        {
            name = "Transportes Paulo Almeida",
            location = "Aveiro",
            coords = {x = -2000.0, y = -1500.0, z = 15.0},
            specialty = "Distribuição Automóvel",
            fleet_size = 25,
            reputation = 88
        },
        {
            name = "Rodoviária Nacional",
            location = "Lisboa",
            coords = {x = -1800.0, y = -1200.0, z = 15.0},
            specialty = "Transporte Nacional",
            fleet_size = 150,
            reputation = 92
        },
        {
            name = "Transportes J. Amaral",
            location = "Porto", 
            coords = {x = -1900.0, y = -1300.0, z = 15.0},
            specialty = "Logística Industrial",
            fleet_size = 45,
            reputation = 85
        },
        {
            name = "Luís Simões",
            location = "Sintra",
            coords = {x = -1750.0, y = -1100.0, z = 15.0},
            specialty = "Distribuição Nacional",
            fleet_size = 200,
            reputation = 95
        }
    },

    -- Distribution routes across Portugal
    distribution_routes = {
        {
            name = "Norte - Sul",
            from = "Fábrica Autoeuropa (Palmela)",
            to_areas = {"Lisboa", "Porto", "Coimbra", "Braga"},
            distance_km = {50, 320, 200, 380},
            delivery_time_hours = {1, 4, 2.5, 5}
        },
        {
            name = "Centro - Litoral",
            from = "Centro Logístico Coimbra",
            to_areas = {"Aveiro", "Leiria", "Viseu", "Castelo Branco"},
            distance_km = {60, 80, 90, 150},
            delivery_time_hours = {1, 1.2, 1.5, 2}
        },
        {
            name = "Sul - Algarve",
            from = "Hub Setúbal",
            to_areas = {"Évora", "Beja", "Faro", "Portimão"},
            distance_km = {90, 150, 220, 250},
            delivery_time_hours = {1.5, 2, 3, 3.5}
        }
    },

    -- Active delivery jobs
    active_deliveries = {},
    available_trucks = {},
    driver_assignments = {}
}

-- Create delivery job
function LogisticsSystem.CreateDeliveryJob(orderId, pickupLocation, deliveryLocation, vehicleCount, urgency)
    -- Determine required truck type
    local truckType = LogisticsSystem.GetRequiredTruckType(vehicleCount)
    local truck = LogisticsSystem.truck_types[truckType]
    
    -- Calculate route and pricing
    local distance = LogisticsSystem.CalculateDistance(pickupLocation, deliveryLocation)
    local estimated_time = distance / 80 -- Average 80km/h
    local fuel_cost = (distance / 100) * truck.fuel_consumption * 1.45 -- €1.45/L diesel
    local driver_cost = estimated_time * 15 -- €15/hour
    local truck_cost = truck.daily_rental / 24 * estimated_time -- Hourly truck cost
    
    local base_price = fuel_cost + driver_cost + truck_cost + 100 -- €100 profit margin
    
    -- Apply urgency multiplier
    local urgency_multipliers = {normal = 1.0, urgent = 1.3, express = 1.6}
    local final_price = base_price * (urgency_multipliers[urgency] or 1.0)
    
    -- Create delivery job
    local jobId = "DELIVERY_" .. os.time() .. "_" .. math.random(1000, 9999)
    LogisticsSystem.active_deliveries[jobId] = {
        order_id = orderId,
        pickup_location = pickupLocation,
        delivery_location = deliveryLocation,
        vehicle_count = vehicleCount,
        truck_type = truckType,
        truck_model = truck.model,
        distance_km = distance,
        estimated_time = estimated_time,
        urgency = urgency,
        price = final_price,
        fuel_cost = fuel_cost,
        status = "available",
        created_time = os.time(),
        assigned_driver = nil,
        assigned_company = nil
    }
    
    -- Notify available logistics companies
    LogisticsSystem.NotifyLogisticsCompanies(jobId)
    
    return jobId, final_price
end

-- Get required truck type based on vehicle count
function LogisticsSystem.GetRequiredTruckType(vehicleCount)
    if vehicleCount <= 3 then
        return "pequeno"
    elseif vehicleCount <= 8 then
        return "medio"
    elseif vehicleCount <= 12 then
        return "grande"
    else
        return "cegonha" -- Specialized car carrier
    end
end

-- Assign delivery to player driver
function LogisticsSystem.AssignDelivery(playerId, jobId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    local job = LogisticsSystem.active_deliveries[jobId]
    if not job or job.status ~= "available" then
        return false, "Trabalho não disponível"
    end
    
    -- Check if player has appropriate license
    local truck = LogisticsSystem.truck_types[job.truck_type]
    local playerJob = Player.PlayerData.job
    
    if playerJob.name ~= "logistics" and playerJob.name ~= "trucker" then
        return false, "Precisa de ser motorista de camiões"
    end
    
    -- Check license (simplified for demo)
    local hasLicense = true -- In real implementation, check player licenses
    if not hasLicense then
        return false, string.format("Precisa de carta %s para este camião", truck.driver_license)
    end
    
    -- Assign job
    job.assigned_driver = playerId
    job.status = "assigned"
    job.assignment_time = os.time()
    
    LogisticsSystem.driver_assignments[playerId] = jobId
    
    -- Spawn truck for player
    LogisticsSystem.SpawnDeliveryTruck(playerId, job)
    
    TriggerClientEvent('QBCore:Notify', playerId,
        string.format("🚛 Trabalho aceite!\nRecolha: %s\nEntrega: %s\nPagamento: €%.2f",
            job.pickup_location, job.delivery_location, job.price), "success", 8000)
    
    return true
end

-- Spawn delivery truck
function LogisticsSystem.SpawnDeliveryTruck(playerId, job)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return end
    
    local playerCoords = GetEntityCoords(GetPlayerPed(playerId))
    local spawnCoords = vector3(playerCoords.x + 5.0, playerCoords.y + 5.0, playerCoords.z)
    
    -- Spawn truck
    QBCore.Functions.CreateCallback('qb-vehiclekeys:server:CreateVehicle', function(vehicle)
        if vehicle then
            -- Set as company vehicle
            TriggerClientEvent('pt-logistics:setDeliveryTruck', playerId, vehicle, job)
        end
    end, job.truck_model, spawnCoords, true)
    
    -- Set GPS to pickup location
    TriggerClientEvent('pt-logistics:setDeliveryRoute', playerId, job)
end

-- Complete delivery
function LogisticsSystem.CompleteDelivery(playerId, jobId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    local job = LogisticsSystem.active_deliveries[jobId]
    if not job or job.assigned_driver ~= playerId then
        return false, "Trabalho não encontrado ou não atribuído"
    end
    
    -- Calculate final payment (base + performance bonus)
    local delivery_time = os.time() - job.assignment_time
    local time_bonus = 0
    
    if delivery_time < job.estimated_time * 3600 * 0.9 then -- 10% faster
        time_bonus = job.price * 0.1 -- 10% bonus
    end
    
    local final_payment = job.price + time_bonus
    
    -- Pay driver (logistics company takes 20% cut)
    local driver_payment = final_payment * 0.8
    Player.Functions.AddMoney('bank', driver_payment)
    
    -- Update job status
    job.status = "completed"
    job.completion_time = os.time()
    job.final_payment = final_payment
    
    -- Clean up assignment
    LogisticsSystem.driver_assignments[playerId] = nil
    
    -- Record in database
    MySQL.insert('INSERT INTO pt_logistics_deliveries (job_id, driver_id, pickup_location, delivery_location, distance_km, payment, completion_time) VALUES (?, ?, ?, ?, ?, ?, ?)', {
        jobId,
        Player.PlayerData.citizenid,
        job.pickup_location,
        job.delivery_location,
        job.distance_km,
        final_payment,
        os.date('%Y-%m-%d %H:%M:%S')
    })
    
    TriggerClientEvent('QBCore:Notify', playerId,
        string.format("✅ Entrega concluída!\nPagamento: €%.2f%s",
            driver_payment, time_bonus > 0 and string.format("\nBónus pontualidade: €%.2f", time_bonus) or ""), 
        "success", 8000)
    
    return true
end

-- Calculate distance between locations (simplified)
function LogisticsSystem.CalculateDistance(location1, location2)
    -- Portuguese city distances (simplified)
    local distances = {
        ["Lisboa"] = {Porto = 320, Coimbra = 200, Faro = 280, Braga = 380},
        ["Porto"] = {Lisboa = 320, Coimbra = 120, Faro = 600, Braga = 60},
        ["Coimbra"] = {Lisboa = 200, Porto = 120, Faro = 480, Braga = 180},
        ["Faro"] = {Lisboa = 280, Porto = 600, Coimbra = 480, Braga = 640},
        ["Braga"] = {Lisboa = 380, Porto = 60, Coimbra = 180, Faro = 640}
    }
    
    -- Extract city names (simplified)
    local city1 = location1:match("([^,]+)")
    local city2 = location2:match("([^,]+)")
    
    if distances[city1] and distances[city1][city2] then
        return distances[city1][city2]
    end
    
    return math.random(50, 300) -- Random distance for unknown routes
end

-- Notify logistics companies of new job
function LogisticsSystem.NotifyLogisticsCompanies(jobId)
    local job = LogisticsSystem.active_deliveries[jobId]
    if not job then return end
    
    -- Find player-owned logistics companies
    for _, Player in pairs(QBCore.Functions.GetPlayers()) do
        local PlayerData = QBCore.Functions.GetPlayer(Player)
        if PlayerData and (PlayerData.PlayerData.job.name == "logistics" or PlayerData.PlayerData.job.name == "trucker") then
            TriggerClientEvent('pt-logistics:newDeliveryJob', Player, {
                job_id = jobId,
                pickup = job.pickup_location,
                delivery = job.delivery_location,
                vehicle_count = job.vehicle_count,
                truck_type = job.truck_type,
                distance = job.distance_km,
                payment = job.price,
                urgency = job.urgency
            })
        end
    end
end

-- Get available delivery jobs for player
function LogisticsSystem.GetAvailableJobs(playerId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return {} end
    
    local available = {}
    for jobId, job in pairs(LogisticsSystem.active_deliveries) do
        if job.status == "available" then
            table.insert(available, {
                id = jobId,
                pickup = job.pickup_location,
                delivery = job.delivery_location,
                vehicles = job.vehicle_count,
                truck = job.truck_type,
                distance = job.distance_km,
                payment = job.price,
                urgency = job.urgency
            })
        end
    end
    
    return available
end

-- Export functions
exports('CreateDeliveryJob', LogisticsSystem.CreateDeliveryJob)
exports('AssignDelivery', LogisticsSystem.AssignDelivery)
exports('CompleteDelivery', LogisticsSystem.CompleteDelivery)
exports('GetAvailableJobs', LogisticsSystem.GetAvailableJobs)

-- Register events
RegisterNetEvent('pt-logistics:acceptJob', function(jobId)
    local src = source
    LogisticsSystem.AssignDelivery(src, jobId)
end)

RegisterNetEvent('pt-logistics:completeDelivery', function(jobId)
    local src = source
    LogisticsSystem.CompleteDelivery(src, jobId)
end)

-- Initialize system
CreateThread(function()
    print("🚛 Sistema de Logística Português carregado!")
    print("📦 Distribuição de veículos realista")
    print("🇵🇹 Empresas portuguesas de transportes")
    print("🛣️ Rotas nacionais calculadas")
end)
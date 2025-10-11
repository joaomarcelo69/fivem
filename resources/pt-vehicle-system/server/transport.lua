-- 🇵🇹 Portuguese Vehicle System - Taxi & Uber System
-- Intelligent dispatch prioritizing players over NPCs

local QBCore = exports['qb-core']:GetCoreObject()

-- Portuguese taxi/uber companies
local TransportServices = {
    -- Traditional Portuguese taxis
    taxi_companies = {
        {
            name = "Táxis de Lisboa",
            city = "Lisboa",
            color = "cream",
            vehicle_model = "taxi",
            base_fare = 3.50,
            per_km = 0.75,
            waiting_time = 0.25, -- per minute
            phone_number = "211234567",
            dispatch_coords = {x = -234.5, y = -867.2, z = 30.5}
        },
        {
            name = "Táxis do Porto", 
            city = "Porto",
            color = "white",
            vehicle_model = "taxi",
            base_fare = 3.25,
            per_km = 0.70,
            waiting_time = 0.20,
            phone_number = "223456789",
            dispatch_coords = {x = -1821.5, y = -1207.3, z = 13.0}
        },
        {
            name = "Táxis de Coimbra",
            city = "Coimbra", 
            color = "yellow",
            vehicle_model = "taxi",
            base_fare = 3.00,
            per_km = 0.65,
            waiting_time = 0.20,
            phone_number = "239876543",
            dispatch_coords = {x = 1968.4, y = 3815.7, z = 33.4}
        }
    },

    -- Modern ride-sharing (Portuguese Uber/Bolt)
    rideshare_companies = {
        {
            name = "Uber Portugal",
            types = {
                {
                    name = "UberX",
                    vehicle_models = {"asea", "premier", "washington"},
                    base_fare = 2.50,
                    per_km = 0.60,
                    surge_multiplier = 1.0
                },
                {
                    name = "Uber Comfort",
                    vehicle_models = {"oracle", "schafter2", "cognoscenti"},
                    base_fare = 4.00,
                    per_km = 0.90,
                    surge_multiplier = 1.0
                },
                {
                    name = "Uber Green",
                    vehicle_models = {"dilettante", "khamelion", "voltic"},
                    base_fare = 2.80,
                    per_km = 0.65,
                    surge_multiplier = 1.0,
                    eco_bonus = true
                }
            }
        },
        {
            name = "Bolt Portugal",
            types = {
                {
                    name = "Bolt",
                    vehicle_models = {"blista", "asea", "premier"},
                    base_fare = 2.30,
                    per_km = 0.55,
                    surge_multiplier = 1.0
                },
                {
                    name = "Bolt Premium",
                    vehicle_models = {"oracle", "cognoscenti", "schafter2"},
                    base_fare = 3.50,
                    per_km = 0.85,
                    surge_multiplier = 1.0
                }
            }
        },
        {
            name = "Free Now Portugal",
            types = {
                {
                    name = "Free Now",
                    vehicle_models = {"asea", "washington", "premier"},
                    base_fare = 2.40,
                    per_km = 0.58,
                    surge_multiplier = 1.0
                }
            }
        }
    },

    -- Active rides tracking
    active_rides = {},
    available_drivers = {},
    ride_requests = {}
}

-- Intelligent driver dispatch system
function TransportServices.FindBestDriver(pickup_coords, service_type, ride_type)
    local available_drivers = {}
    
    -- 1. PRIORITY: Find real players who are drivers
    local players = QBCore.Functions.GetPlayers()
    for _, playerId in ipairs(players) do
        local Player = QBCore.Functions.GetPlayer(playerId)
        if Player then
            local job = Player.PlayerData.job
            
            -- Check if player is a taxi/uber driver and on duty
            if (job.name == "taxi" or job.name == "uber") and job.onduty then
                local playerCoords = GetEntityCoords(GetPlayerPed(playerId))
                local distance = #(pickup_coords - playerCoords)
                
                table.insert(available_drivers, {
                    type = "player",
                    id = playerId,
                    coords = playerCoords,
                    distance = distance,
                    name = Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname,
                    vehicle = GetVehiclePedIsIn(GetPlayerPed(playerId), false),
                    rating = Player.PlayerData.metadata.taxi_rating or 4.5
                })
            end
        end
    end
    
    -- 2. FALLBACK: Create NPC driver only if no players available
    if #available_drivers == 0 then
        -- Create temporary NPC driver
        local npc_spawn = TransportServices.GetNearestSpawnPoint(pickup_coords)
        table.insert(available_drivers, {
            type = "npc",
            id = "npc_" .. math.random(10000, 99999),
            coords = npc_spawn,
            distance = #(pickup_coords - npc_spawn),
            name = TransportServices.GetRandomPortugueseName(),
            vehicle = nil, -- Will spawn
            rating = math.random(40, 50) / 10
        })
    end
    
    -- Sort by distance (closest first)
    table.sort(available_drivers, function(a, b)
        return a.distance < b.distance
    end)
    
    return available_drivers[1] -- Return best driver
end

-- Request ride function
function TransportServices.RequestRide(playerId, pickup_coords, destination_coords, service_type, ride_type)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    -- Calculate estimated price and time
    local distance = #(pickup_coords - destination_coords) / 1000 -- Convert to km
    local service_info = TransportServices.GetServiceInfo(service_type, ride_type)
    
    local estimated_price = service_info.base_fare + (distance * service_info.per_km)
    local estimated_time = math.ceil(distance * 2) -- Rough estimate: 2 minutes per km
    
    -- Apply surge pricing if needed
    estimated_price = estimated_price * service_info.surge_multiplier
    
    -- Find best driver
    local driver = TransportServices.FindBestDriver(pickup_coords, service_type, ride_type)
    if not driver then
        return false, "Nenhum motorista disponível no momento"
    end
    
    -- Create ride request
    local ride_id = "ride_" .. os.time() .. "_" .. playerId
    TransportServices.ride_requests[ride_id] = {
        passenger_id = playerId,
        driver = driver,
        pickup_coords = pickup_coords,
        destination_coords = destination_coords,
        service_type = service_type,
        ride_type = ride_type,
        estimated_price = estimated_price,
        estimated_time = estimated_time,
        status = "requested",
        request_time = os.time()
    }
    
    -- Notify driver
    if driver.type == "player" then
        TriggerClientEvent('pt-transport:newRideRequest', driver.id, {
            ride_id = ride_id,
            passenger_name = Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname,
            pickup_coords = pickup_coords,
            destination_coords = destination_coords,
            estimated_price = estimated_price,
            distance = driver.distance
        })
    else
        -- Auto-accept for NPC drivers
        TransportServices.AcceptRide(ride_id, driver.id)
    end
    
    -- Notify passenger
    TriggerClientEvent('pt-transport:rideRequested', playerId, {
        ride_id = ride_id,
        driver_name = driver.name,
        driver_rating = driver.rating,
        estimated_price = estimated_price,
        estimated_time = estimated_time,
        eta = math.ceil(driver.distance / 500) -- ETA in minutes
    })
    
    return true, ride_id
end

-- Accept ride (driver)
function TransportServices.AcceptRide(ride_id, driver_id)
    local ride = TransportServices.ride_requests[ride_id]
    if not ride then return false end
    
    ride.status = "accepted"
    ride.accept_time = os.time()
    
    -- Move to active rides
    TransportServices.active_rides[ride_id] = ride
    TransportServices.ride_requests[ride_id] = nil
    
    -- Notify passenger
    TriggerClientEvent('pt-transport:rideAccepted', ride.passenger_id, {
        ride_id = ride_id,
        driver_name = ride.driver.name,
        eta = math.ceil(ride.driver.distance / 500)
    })
    
    -- If NPC driver, spawn and send to pickup
    if ride.driver.type == "npc" then
        TransportServices.SpawnNPCDriver(ride_id)
    end
    
    return true
end

-- Complete ride and handle payment
function TransportServices.CompleteRide(ride_id, actual_distance)
    local ride = TransportServices.active_rides[ride_id]
    if not ride then return false end
    
    local Player = QBCore.Functions.GetPlayer(ride.passenger_id)
    if not Player then return false end
    
    -- Calculate final price
    local service_info = TransportServices.GetServiceInfo(ride.service_type, ride.ride_type)
    local final_price = service_info.base_fare + (actual_distance * service_info.per_km)
    
    -- Apply surge pricing
    final_price = final_price * service_info.surge_multiplier
    
    -- Round to nearest 10 cents (Portuguese style)
    final_price = math.ceil(final_price * 10) / 10
    
    -- Charge passenger
    if not Player.Functions.RemoveMoney('bank', final_price) then
        if not Player.Functions.RemoveMoney('cash', final_price) then
            TriggerClientEvent('QBCore:Notify', ride.passenger_id, "Não tem dinheiro suficiente para pagar a corrida!", "error")
            return false
        end
    end
    
    -- Pay driver (if player)
    if ride.driver.type == "player" then
        local Driver = QBCore.Functions.GetPlayer(ride.driver.id)
        if Driver then
            local driver_cut = final_price * 0.75 -- Driver gets 75%
            Driver.Functions.AddMoney('bank', driver_cut)
            
            TriggerClientEvent('QBCore:Notify', ride.driver.id, 
                string.format("💰 Corrida completada! Ganhou: €%.2f", driver_cut), "success")
        end
    end
    
    -- Record ride in database
    MySQL.insert('INSERT INTO pt_transport_rides (passenger_id, driver_name, service_type, pickup_coords, destination_coords, distance, price, completed_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)', {
        Player.PlayerData.citizenid,
        ride.driver.name,
        ride.service_type .. " - " .. ride.ride_type,
        json.encode(ride.pickup_coords),
        json.encode(ride.destination_coords),
        actual_distance,
        final_price,
        os.date('%Y-%m-%d %H:%M:%S')
    })
    
    -- Notify passenger
    TriggerClientEvent('QBCore:Notify', ride.passenger_id, 
        string.format("🚖 Corrida completada! Preço: €%.2f", final_price), "success")
    
    -- Clean up
    TransportServices.active_rides[ride_id] = nil
    
    return true
end

-- Utility functions
function TransportServices.GetServiceInfo(service_type, ride_type)
    if service_type == "taxi" then
        for _, company in ipairs(TransportServices.taxi_companies) do
            if company.name:lower():find(ride_type:lower()) then
                return company
            end
        end
        return TransportServices.taxi_companies[1] -- Default to first
    else
        for _, company in ipairs(TransportServices.rideshare_companies) do
            for _, type in ipairs(company.types) do
                if type.name == ride_type then
                    return type
                end
            end
        end
        return TransportServices.rideshare_companies[1].types[1] -- Default
    end
end

function TransportServices.GetNearestSpawnPoint(coords)
    local spawn_points = {
        {x = -234.5, y = -867.2, z = 30.5}, -- Lisboa
        {x = -1821.5, y = -1207.3, z = 13.0}, -- Porto  
        {x = 1968.4, y = 3815.7, z = 33.4}, -- Coimbra
        {x = -1037.5, y = -2893.6, z = 13.9}, -- Airport
        {x = -203.5, y = -1308.1, z = 31.3} -- City center
    }
    
    local closest = spawn_points[1]
    local closest_distance = #(coords - vector3(closest.x, closest.y, closest.z))
    
    for _, point in ipairs(spawn_points) do
        local distance = #(coords - vector3(point.x, point.y, point.z))
        if distance < closest_distance then
            closest = point
            closest_distance = distance
        end
    end
    
    return vector3(closest.x, closest.y, closest.z)
end

function TransportServices.GetRandomPortugueseName()
    local first_names = {"João", "Maria", "António", "Ana", "Carlos", "Fernanda", "Pedro", "Sofia", "Miguel", "Catarina"}
    local last_names = {"Silva", "Santos", "Ferreira", "Pereira", "Rodrigues", "Martins", "Costa", "Gomes", "Sousa", "Carvalho"}
    
    return first_names[math.random(#first_names)] .. " " .. last_names[math.random(#last_names)]
end

function TransportServices.SpawnNPCDriver(ride_id)
    local ride = TransportServices.active_rides[ride_id]
    if not ride then return end
    
    -- This would spawn an NPC vehicle and route it to pickup
    -- Implementation would depend on your NPC/AI system
    CreateThread(function()
        Wait(math.random(30, 90) * 1000) -- Simulate travel time
        
        -- Notify passenger that driver arrived
        TriggerClientEvent('pt-transport:driverArrived', ride.passenger_id, {
            ride_id = ride_id,
            driver_name = ride.driver.name
        })
    end)
end

-- Export functions
exports('RequestRide', TransportServices.RequestRide)
exports('AcceptRide', TransportServices.AcceptRide)
exports('CompleteRide', TransportServices.CompleteRide)

-- Register events
RegisterNetEvent('pt-transport:requestRide', function(pickup, destination, service, ride_type)
    local src = source
    TransportServices.RequestRide(src, pickup, destination, service, ride_type)
end)

RegisterNetEvent('pt-transport:acceptRide', function(ride_id)
    local src = source
    TransportServices.AcceptRide(ride_id, src)
end)

RegisterNetEvent('pt-transport:completeRide', function(ride_id, distance)
    TransportServices.CompleteRide(ride_id, distance)
end)

-- Initialize
CreateThread(function()
    print("🚖 Sistema de Transportes Português carregado!")
    print("🚕 Táxis tradicionais portugueses")
    print("📱 Uber, Bolt, Free Now Portugal")
    print("👥 Prioridade para motoristas jogadores")
    print("🤖 NPCs apenas como último recurso")
end)
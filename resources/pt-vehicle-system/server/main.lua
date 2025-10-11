-- 🇵🇹 Portuguese Vehicle System
-- Car dealers, rentals, and transport services

local QBCore = exports['qb-core']:GetCoreObject()

-- Portuguese Car Market Data
local VehicleSystem = {
    -- Real Portuguese car dealers
    stands = {
        {
            name = "AutoEuropa Lisboa",
            location = "Lisboa",
            coords = {x = -56.79, y = -1096.58, z = 26.42, w = 25.0},
            type = "premium",
            brands = {"volkswagen", "audi", "skoda", "seat"},
            specialty = "Grupo Volkswagen",
            npc_model = "a_m_m_business_01",
            npc_name = "Carlos Silva"
        },
        {
            name = "Renault Porto",
            location = "Porto", 
            coords = {x = -1255.6, y = -361.16, z = 36.91, w = 26.61},
            type = "mainstream",
            brands = {"renault", "dacia", "nissan"},
            specialty = "Aliança Renault-Nissan",
            npc_model = "a_m_y_business_02",
            npc_name = "João Pereira"
        },
        {
            name = "Toyota Coimbra",
            location = "Coimbra",
            coords = {x = 1204.5, y = 2667.2, z = 37.8, w = 180.0},
            type = "mainstream", 
            brands = {"toyota", "lexus"},
            specialty = "Híbridos e Elétricos",
            npc_model = "a_f_y_business_01",
            npc_name = "Ana Costa"
        },
        {
            name = "Caetano Baviera",
            location = "Lisboa",
            coords = {x = -1160.9, y = -2007.1, z = 13.2, w = 135.0},
            type = "luxury",
            brands = {"bmw", "mercedes", "audi"},
            specialty = "Veículos Premium",
            npc_model = "a_m_m_business_01",
            npc_name = "Miguel Santos"
        },
        {
            name = "Ford Braga",
            location = "Braga",
            coords = {x = -37.5, y = -1108.5, z = 26.4, w = 160.0},
            type = "mainstream",
            brands = {"ford", "volvo"},
            specialty = "Comerciais e SUVs",
            npc_model = "a_m_y_business_03",
            npc_name = "Rui Oliveira"
        }
    },

    -- Portuguese car models with realistic prices
    vehicles = {
        -- Popular Portuguese cars
        {
            model = "blista",
            brand = "renault",
            name = "Renault Clio",
            category = "citadino",
            price_new = 16500, -- Reduzido de €18500
            price_used = 11000, -- Reduzido de €12000
            fuel_type = "gasoline",
            popular_in_portugal = true
        },
        {
            model = "asea",
            brand = "volkswagen", 
            name = "VW Golf",
            category = "compacto",
            price_new = 22000, -- Reduzido de €25000
            price_used = 15000, -- Reduzido de €16500
            fuel_type = "gasoline",
            popular_in_portugal = true
        },
        {
            model = "premier",
            brand = "toyota",
            name = "Toyota Corolla",
            category = "sedan",
            price_new = 25000, -- Reduzido de €28000
            price_used = 17000, -- Reduzido de €18500
            fuel_type = "hybrid",
            popular_in_portugal = true
        },
        {
            model = "washington",
            brand = "seat",
            name = "SEAT Leon",
            category = "compacto",
            price_new = 19500, -- Reduzido de €22000
            price_used = 13500, -- Reduzido de €14500
            fuel_type = "gasoline",
            popular_in_portugal = true
        },
        {
            model = "oracle",
            brand = "bmw",
            name = "BMW Série 3",
            category = "executivo",
            price_new = 38000, -- Reduzido de €45000
            price_used = 25000, -- Reduzido de €28000
            fuel_type = "gasoline",
            popular_in_portugal = false
        },
        {
            model = "cognoscenti",
            brand = "mercedes",
            name = "Mercedes Classe E",
            category = "executivo",
            price_new = 48000, -- Reduzido de €55000
            price_used = 32000, -- Reduzido de €35000
            fuel_type = "gasoline",
            popular_in_portugal = false
        },
        -- Motorcycles popular in Portugal
        {
            model = "pcj",
            brand = "yamaha",
            name = "Yamaha MT-07",
            category = "mota",
            price_new = 8500,
            price_used = 5500,
            fuel_type = "gasoline",
            popular_in_portugal = true
        },
        {
            model = "bati",
            brand = "honda",
            name = "Honda CBR 600",
            category = "mota",
            price_new = 12000,
            price_used = 7500,
            fuel_type = "gasoline",
            popular_in_portugal = true
        }
    },

    -- Rent-a-car companies (real Portuguese companies)
    rental_companies = {
        {
            name = "Avis Portugal",
            locations = {
                {name = "Aeroporto Lisboa", coords = {x = -1037.5, y = -2893.6, z = 13.9, w = 60.0}},
                {name = "Aeroporto Porto", coords = {x = -1266.0, y = -3013.1, z = 13.9, w = 330.0}},
                {name = "Centro Lisboa", coords = {x = -203.5, y = -1308.1, z = 31.3, w = 180.0}}
            },
            fleet = {
                economy = {
                    {model = "blista", name = "Renault Clio", price_day = 18}, -- Reduzido de €25
                    {model = "dilettante", name = "Peugeot 208", price_day = 16}, -- Reduzido de €23
                    {model = "issi2", name = "Fiat 500", price_day = 15} -- Reduzido de €22
                },
                intermediate = {
                    {model = "asea", name = "VW Golf", price_day = 25}, -- Reduzido de €35
                    {model = "washington", name = "SEAT Leon", price_day = 23}, -- Reduzido de €33
                    {model = "stanier", name = "Opel Astra", price_day = 22} -- Reduzido de €32
                },
                premium = {
                    {model = "oracle", name = "BMW Série 3", price_day = 45}, -- Reduzido de €65
                    {model = "cognoscenti", name = "Mercedes Classe C", price_day = 48}, -- Reduzido de €70
                    {model = "schafter2", name = "Audi A4", price_day = 46} -- Reduzido de €68
                }
            },
            npc_model = "a_f_y_business_02",
            npc_name = "Sofia Rodrigues"
        },
        {
            name = "Hertz Portugal", 
            locations = {
                {name = "Estação Oriente", coords = {x = -537.8, y = -2225.2, z = 6.4, w = 135.0}},
                {name = "Centro Porto", coords = {x = -1821.5, y = -1207.3, z = 13.0, w = 45.0}}
            },
            fleet = {
                economy = {
                    {model = "blista", name = "Renault Clio", price_day = 27},
                    {model = "prairie", name = "Citroen C3", price_day = 25}
                },
                intermediate = {
                    {model = "premier", name = "Toyota Corolla", price_day = 38},
                    {model = "fugitive", name = "Hyundai i30", price_day = 36}
                },
                suv = {
                    {model = "gresley", name = "Toyota RAV4", price_day = 55},
                    {model = "cavalcade", name = "Nissan X-Trail", price_day = 52}
                }
            },
            npc_model = "a_m_y_business_01",
            npc_name = "Tiago Fernandes"
        },
        {
            name = "Europcar Portugal",
            locations = {
                {name = "Aeroporto Faro", coords = {x = -1613.0, y = -1029.5, z = 13.1, w = 230.0}},
                {name = "Centro Coimbra", coords = {x = 1968.4, y = 3815.7, z = 33.4, w = 30.0}}
            },
            fleet = {
                economy = {
                    {model = "blista", name = "Renault Clio", price_day = 24},
                    {model = "rhapsody", name = "Dacia Sandero", price_day = 20}
                },
                family = {
                    {model = "minivan", name = "Renault Espace", price_day = 45},
                    {model = "journey", name = "Peugeot 5008", price_day = 42}
                }
            },
            npc_model = "a_f_m_business_02",
            npc_name = "Carla Mendes"
        }
    },

    -- Motorcycle rental (popular in Portugal)
    moto_rental = {
        {
            name = "MotoRent Lisboa",
            location = {name = "Cais do Sodré", coords = {x = -872.5, y = -1103.2, z = 2.5, w = 120.0}},
            fleet = {
                {model = "pcj", name = "Yamaha MT-07", price_day = 35},
                {model = "akuma", name = "Honda CB650R", price_day = 40},
                {model = "bati", name = "Kawasaki Ninja", price_day = 45},
                {model = "faggio2", name = "Vespa Primavera", price_day = 20}
            },
            npc_model = "a_m_y_motox_01",
            npc_name = "Bruno Moreira"
        },
        {
            name = "Porto Bike Rental",
            location = {name = "Ribeira", coords = {x = -1430.5, y = -2647.2, z = 13.9, w = 210.0}},
            fleet = {
                {model = "pcj", name = "Yamaha MT-07", price_day = 32},
                {model = "sanchez", name = "Honda CRF250L", price_day = 38},
                {model = "faggio", name = "Piaggio Liberty", price_day = 18}
            },
            npc_model = "a_f_y_motox_01", 
            npc_name = "Rita Gomes"
        }
    }
}

-- Vehicle purchase system
function VehicleSystem.PurchaseVehicle(playerId, vehicleModel, dealershipId, isUsed)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end

    local vehicle = VehicleSystem.GetVehicleByModel(vehicleModel)
    if not vehicle then return false, "Veículo não encontrado" end

    local dealership = VehicleSystem.stands[dealershipId]
    if not dealership then return false, "Stand não encontrado" end

    -- Check if dealership sells this brand
    local canSell = false
    for _, brand in ipairs(dealership.brands) do
        if brand == vehicle.brand then
            canSell = true
            break
        end
    end

    if not canSell then
        return false, string.format("%s não vende %s", dealership.name, vehicle.brand)
    end

    local price = isUsed and vehicle.price_used or vehicle.price_new
    
    -- Apply Portuguese taxes (IVA 23%)
    local iva = price * 0.23
    local iuc = VehicleSystem.CalculateIUC(vehicle)
    local total_price = price + iva + iuc

    -- Check if player can afford
    if not Player.Functions.RemoveMoney('bank', total_price) then
        return false, string.format("Dinheiro insuficiente! Preço: €%.2f", total_price)
    end

    -- Generate Portuguese license plate
    local plate = VehicleSystem.GeneratePortuguesePlate()

    -- Create vehicle in database
    MySQL.insert('INSERT INTO player_vehicles (license, citizenid, vehicle, hash, mods, plate, state) VALUES (?, ?, ?, ?, ?, ?, ?)', {
        Player.PlayerData.license,
        Player.PlayerData.citizenid,
        vehicleModel,
        GetHashKey(vehicleModel),
        '{}',
        plate,
        0
    })

    -- Record purchase
    MySQL.insert('INSERT INTO pt_vehicle_purchases (citizenid, vehicle_name, plate, price, dealership, purchase_date) VALUES (?, ?, ?, ?, ?, ?)', {
        Player.PlayerData.citizenid,
        vehicle.name,
        plate,
        total_price,
        dealership.name,
        os.date('%Y-%m-%d %H:%M:%S')
    })

    TriggerClientEvent('QBCore:Notify', playerId, 
        string.format("🚗 %s comprado!\nMatrícula: %s\nPreço: €%.2f (IVA: €%.2f, IUC: €%.2f)", 
            vehicle.name, plate, price, iva, iuc), "success", 10000)

    return true, plate
end

-- Vehicle rental system
function VehicleSystem.RentVehicle(playerId, vehicleModel, rentalCompanyId, locationId, days)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end

    local company = VehicleSystem.rental_companies[rentalCompanyId]
    if not company then return false, "Empresa de aluguer não encontrada" end

    local vehicle = VehicleSystem.GetRentalVehicle(company, vehicleModel)
    if not vehicle then return false, "Veículo não disponível para aluguer" end

    local total_cost = vehicle.price_day * days
    
    -- Add insurance (€8/day)
    local insurance_cost = 8 * days
    total_cost = total_cost + insurance_cost

    if not Player.Functions.RemoveMoney('bank', total_cost) then
        return false, string.format("Dinheiro insuficiente! Custo: €%.2f", total_cost)
    end

    -- Generate temporary rental plate
    local rental_plate = "RENT" .. math.random(1000, 9999)

    -- Record rental
    local rental_end = os.time() + (days * 24 * 60 * 60)
    MySQL.insert('INSERT INTO pt_vehicle_rentals (citizenid, vehicle_name, plate, company, daily_rate, rental_start, rental_end, total_cost) VALUES (?, ?, ?, ?, ?, ?, ?, ?)', {
        Player.PlayerData.citizenid,
        vehicle.name,
        rental_plate,
        company.name,
        vehicle.price_day,
        os.time(),
        rental_end,
        total_cost
    })

    TriggerClientEvent('QBCore:Notify', playerId, 
        string.format("🚗 %s alugado por %d dias!\n%s\nCusto total: €%.2f (Seguro incluído)", 
            vehicle.name, days, company.name, total_cost), "success", 8000)

    return true, rental_plate
end

-- Portuguese license plate generator
function VehicleSystem.GeneratePortuguesePlate()
    -- Portuguese format: XX-XX-XX or XX-00-XX
    local letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    local numbers = "0123456789"
    
    local plate = ""
    
    -- Generate format XX-00-XX (new Portuguese format)
    for i = 1, 2 do
        plate = plate .. letters:sub(math.random(1, #letters), math.random(1, #letters))
    end
    plate = plate .. "-"
    
    for i = 1, 2 do
        plate = plate .. numbers:sub(math.random(1, #numbers), math.random(1, #numbers))
    end
    plate = plate .. "-"
    
    for i = 1, 2 do
        plate = plate .. letters:sub(math.random(1, #letters), math.random(1, #letters))
    end
    
    return plate
end

-- Calculate Portuguese IUC (road tax)
function VehicleSystem.CalculateIUC(vehicle)
    local base_iuc = {
        citadino = 45,
        compacto = 65,
        sedan = 85,
        executivo = 150,
        suv = 120,
        mota = 25
    }
    
    return base_iuc[vehicle.category] or 65
end

-- Utility functions
function VehicleSystem.GetVehicleByModel(model)
    for _, vehicle in ipairs(VehicleSystem.vehicles) do
        if vehicle.model == model then
            return vehicle
        end
    end
    return nil
end

function VehicleSystem.GetRentalVehicle(company, model)
    for category, vehicles in pairs(company.fleet) do
        for _, vehicle in ipairs(vehicles) do
            if vehicle.model == model then
                return vehicle
            end
        end
    end
    return nil
end

-- Export functions
exports('PurchaseVehicle', VehicleSystem.PurchaseVehicle)
exports('RentVehicle', VehicleSystem.RentVehicle)
exports('GetStands', function() return VehicleSystem.stands end)
exports('GetRentalCompanies', function() return VehicleSystem.rental_companies end)

-- Initialize system
CreateThread(function()
    print("🚗 Sistema de Veículos Português carregado!")
    print("🏪 Stands de carros portugueses")
    print("🚙 Rent-a-car (Avis, Hertz, Europcar)")
    print("🏍️ Aluguer de motas")
    print("🇵🇹 Matrículas portuguesas")
end)

-- Register events
RegisterNetEvent('pt-vehicles:purchaseVehicle', function(vehicleModel, dealershipId, isUsed)
    local src = source
    VehicleSystem.PurchaseVehicle(src, vehicleModel, dealershipId, isUsed)
end)

RegisterNetEvent('pt-vehicles:rentVehicle', function(vehicleModel, companyId, locationId, days)
    local src = source
    VehicleSystem.RentVehicle(src, vehicleModel, companyId, locationId, days)
end)
-- 🇵🇹 Portuguese Business Empire System
-- Players can buy and manage car dealerships, rental companies, and transport fleets

local QBCore = exports['qb-core']:GetCoreObject()

-- Business Empire System
local BusinessEmpire = {
    -- Business types available for purchase
    business_types = {
        dealership = {
            name = "Stand de Automóveis",
            min_investment = 150000, -- €150k minimum (mais realista)
            max_profit_margin = 0.08, -- 8% max profit (reduzido)
            employees_needed = {
                manager = 1,
                salesperson = 1,
                mechanic = 1
            },
            daily_costs = {
                rent = 400, -- €400/dia mais realista
                utilities = 80,
                insurance = 200,
                salaries = 450 -- €150/dia por funcionário
            }
        },
        rental_company = {
            name = "Empresa de Rent-a-Car",
            min_investment = 80000, -- €80k minimum
            max_profit_margin = 0.12, -- 12% max profit
            employees_needed = {
                manager = 1,
                agent = 1
            },
            daily_costs = {
                rent = 250,
                utilities = 50,
                insurance = 150,
                salaries = 300 -- €150/dia por funcionário
            }
        },
        transport_company = {
            name = "Empresa de Transportes",
            min_investment = 200000, -- €200k minimum
            max_profit_margin = 0.15, -- 15% max profit
            employees_needed = {
                manager = 1,
                dispatcher = 1,
                drivers = 3
            },
            daily_costs = {
                rent = 500,
                fuel = 200,
                maintenance = 120,
                insurance = 300,
                salaries = 750 -- €150/dia por funcionário
            }
        },
        logistics_company = {
            name = "Empresa de Logística",
            min_investment = 300000, -- €300k minimum
            max_profit_margin = 0.10, -- 10% max profit
            employees_needed = {
                manager = 1,
                dispatcher = 1,
                drivers = 4,
                mechanics = 1
            },
            daily_costs = {
                rent = 800,
                fuel = 400,
                maintenance = 250,
                insurance = 500,
                salaries = 1050 -- €150/dia por funcionário
            }
        }
    },

    -- Business sizes and their characteristics (adjusted for Portuguese RP)
    business_sizes = {
        pequena = {
            name = "Pequena Empresa",
            max_employees = 3,
            max_vehicles = 5,
            max_locations = 1,
            monthly_tax = 400, -- €400/mês
            expansion_cost_multiplier = 1.0
        },
        media = {
            name = "Média Empresa", 
            max_employees = 8,
            max_vehicles = 15,
            max_locations = 2,
            monthly_tax = 1200, -- €1200/mês
            expansion_cost_multiplier = 1.5
        },
        grande = {
            name = "Grande Empresa",
            max_employees = 15,
            max_vehicles = 30,
            max_locations = 4,
            monthly_tax = 2500, -- €2500/mês
            expansion_cost_multiplier = 2.0
        }
    },

    -- Portuguese business locations available for purchase
    available_locations = {
        {
            id = "autoeuropa_lisboa",
            name = "AutoEuropa Lisboa",
            type = "dealership",
            location = "Avenidas Novas, Lisboa",
            coords = {x = -56.79, y = -1096.58, z = 26.42},
            price = 180000, -- €180k (reduzido de €750k)
            size = "media",
            brand_rights = {"volkswagen", "audi", "skoda", "seat"},
            monthly_rent = 2500, -- €2500/mês
            reputation = 85
        },
        {
            id = "renault_porto",
            name = "Renault Porto",
            type = "dealership", 
            location = "Cedofeita, Porto",
            coords = {x = -1255.6, y = -361.16, z = 36.91},
            price = 150000, -- €150k (reduzido de €650k)
            size = "media",
            brand_rights = {"renault", "dacia", "nissan"},
            monthly_rent = 2200, -- €2200/mês
            reputation = 78
        },
        {
            id = "avis_aeroporto",
            name = "Avis Aeroporto Lisboa",
            type = "rental_company",
            location = "Aeroporto Humberto Delgado",
            coords = {x = -1037.5, y = -2893.6, z = 13.9},
            price = 95000, -- €95k (reduzido de €450k)
            size = "pequena",
            brand_rights = {"avis"},
            monthly_rent = 1800, -- €1800/mês
            reputation = 90
        },
        {
            id = "logistica_norte",
            name = "Centro Logístico do Norte",
            type = "logistics_company",
            location = "Zona Industrial, Maia",
            coords = {x = -1800.0, y = -1200.0, z = 15.0},
            price = 350000, -- €350k (reduzido de €1.5M)
            size = "grande",
            brand_rights = {"scania", "volvo", "mercedes"},
            monthly_rent = 3500, -- €3500/mês
            reputation = 70
        },
        {
            id = "taxi_central_lisboa",
            name = "Central de Táxis Lisboa",
            type = "transport_company",
            location = "Saldanha, Lisboa",
            coords = {x = -234.5, y = -867.2, z = 30.5},
            price = 220000, -- €220k (reduzido de €950k)
            size = "media",
            brand_rights = {"taxi"},
            monthly_rent = 2800, -- €2800/mês
            reputation = 82
        }
    },

    -- Active businesses owned by players
    owned_businesses = {},
    
    -- Vehicle ordering and logistics system
    vehicle_orders = {},
    logistics_routes = {}
}

-- Purchase business function
function BusinessEmpire.PurchaseBusiness(playerId, locationId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end

    local location = BusinessEmpire.GetLocationById(locationId)
    if not location then return false, "Localização não encontrada" end

    -- Check if already owned
    if BusinessEmpire.IsBusinessOwned(locationId) then
        return false, "Esta empresa já tem proprietário"
    end

    -- Check if player can afford
    if not Player.Functions.RemoveMoney('bank', location.price) then
        return false, string.format("Dinheiro insuficiente! Preço: €%.2f", location.price)
    end

    -- Create business record
    local business = {
        id = locationId,
        owner_citizenid = Player.PlayerData.citizenid,
        type = location.type,
        size = location.size,
        purchase_date = os.time(),
        employees = {},
        vehicles = {},
        inventory = {},
        reputation = location.reputation,
        profit_margin = 0.05, -- Start with 5%
        cash_flow = 0,
        monthly_profit = 0,
        upgrade_level = 1
    }

    BusinessEmpire.owned_businesses[locationId] = business

    -- Save to database
    MySQL.insert('INSERT INTO pt_owned_businesses (location_id, owner_citizenid, business_data, purchase_date) VALUES (?, ?, ?, ?)', {
        locationId,
        Player.PlayerData.citizenid,
        json.encode(business),
        os.date('%Y-%m-%d %H:%M:%S')
    })

    TriggerClientEvent('QBCore:Notify', playerId, 
        string.format("🏢 Parabéns! Adquiriu %s!\nInvestimento: €%.2f\nReceita mensal estimada: €%.2f", 
            location.name, location.price, location.monthly_rent * 0.8), "success", 10000)

    return true
end

-- Order vehicles for dealership
function BusinessEmpire.OrderVehicles(playerId, businessId, vehicleOrders)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end

    local business = BusinessEmpire.owned_businesses[businessId]
    if not business or business.owner_citizenid ~= Player.PlayerData.citizenid then
        return false, "Não é proprietário desta empresa"
    end

    if business.type ~= "dealership" then
        return false, "Apenas stands podem encomendar veículos"
    end

    local total_cost = 0
    local order_details = {}

    -- Calculate order cost
    for _, order in ipairs(vehicleOrders) do
        local vehicle_data = BusinessEmpire.GetVehicleWholesaleData(order.model)
        if vehicle_data then
            local wholesale_price = vehicle_data.wholesale_price * order.quantity
            total_cost = total_cost + wholesale_price
            
            table.insert(order_details, {
                model = order.model,
                name = vehicle_data.name,
                quantity = order.quantity,
                wholesale_price = vehicle_data.wholesale_price,
                total = wholesale_price,
                delivery_time = vehicle_data.delivery_days
            })
        end
    end

    -- Check if business can afford
    if not Player.Functions.RemoveMoney('bank', total_cost) then
        return false, string.format("Dinheiro insuficiente! Custo total: €%.2f", total_cost)
    end

    -- Create delivery order
    local order_id = "ORDER_" .. os.time() .. "_" .. businessId
    BusinessEmpire.vehicle_orders[order_id] = {
        business_id = businessId,
        order_details = order_details,
        total_cost = total_cost,
        status = "ordered",
        delivery_date = os.time() + (math.random(1, 3) * 24 * 60 * 60), -- 1-3 days
        requires_transport = true
    }

    -- Schedule logistics delivery
    BusinessEmpire.ScheduleLogisticsDelivery(order_id)

    TriggerClientEvent('QBCore:Notify', playerId, 
        string.format("📦 Encomenda realizada!\nCusto: €%.2f\nEntrega estimada: %d dias\nTransporte necessário!", 
            total_cost, math.random(1, 3)), "success", 8000)

    return true, order_id
end

-- Logistics delivery system
function BusinessEmpire.ScheduleLogisticsDelivery(orderId)
    local order = BusinessEmpire.vehicle_orders[orderId]
    if not order then return end

    -- Find available logistics company
    local logistics_companies = BusinessEmpire.GetLogisticsCompanies()
    local selected_company = logistics_companies[1] -- For now, use first available

    if selected_company then
        -- Create delivery route
        local route_id = "ROUTE_" .. os.time() .. "_" .. orderId
        BusinessEmpire.logistics_routes[route_id] = {
            company_id = selected_company.id,
            order_id = orderId,
            pickup_location = "Fábrica Central",
            delivery_location = BusinessEmpire.GetBusinessLocation(order.business_id),
            truck_needed = BusinessEmpire.CalculateTruckSize(order),
            estimated_time = math.random(2, 6) * 60, -- 2-6 hours
            status = "pending",
            driver_assigned = nil
        }

        -- Notify logistics company owner
        local logistics_owner = BusinessEmpire.GetBusinessOwner(selected_company.id)
        if logistics_owner then
            TriggerClientEvent('pt-business:newDeliveryJob', logistics_owner, {
                route_id = route_id,
                pickup = "Fábrica Central", 
                delivery = BusinessEmpire.GetBusinessLocation(order.business_id),
                payment = order.total_cost * 0.05, -- 5% of order value
                truck_type = BusinessEmpire.CalculateTruckSize(order)
            })
        end
    else
        -- Use NPC logistics (automatic delivery)
        CreateThread(function()
            Wait(order.delivery_date - os.time())
            BusinessEmpire.CompleteDelivery(orderId)
        end)
    end
end

-- Complete vehicle delivery
function BusinessEmpire.CompleteDelivery(orderId)
    local order = BusinessEmpire.vehicle_orders[orderId]
    if not order then return end

    local business = BusinessEmpire.owned_businesses[order.business_id]
    if not business then return end

    -- Add vehicles to business inventory
    for _, vehicle in ipairs(order.order_details) do
        for i = 1, vehicle.quantity do
            table.insert(business.vehicles, {
                model = vehicle.model,
                name = vehicle.name,
                cost = vehicle.wholesale_price,
                status = "available",
                condition = "new"
            })
        end
    end

    -- Update order status
    order.status = "delivered"

    -- Notify business owner
    local owner = QBCore.Functions.GetPlayerByCitizenId(business.owner_citizenid)
    if owner then
        TriggerClientEvent('QBCore:Notify', owner.PlayerData.source, 
            string.format("🚚 Entrega concluída!\n%d veículos recebidos no seu stand", 
                #order.order_details), "success")
    end

    -- Save to database
    MySQL.update('UPDATE pt_owned_businesses SET business_data = ? WHERE location_id = ?', {
        json.encode(business),
        order.business_id
    })
end

-- Set vehicle prices and profit margins
function BusinessEmpire.SetVehiclePrices(playerId, businessId, priceList)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end

    local business = BusinessEmpire.owned_businesses[businessId]
    if not business or business.owner_citizenid ~= Player.PlayerData.citizenid then
        return false, "Não é proprietário desta empresa"
    end

    for vehicleModel, newPrice in pairs(priceList) do
        -- Find vehicle in inventory
        for _, vehicle in ipairs(business.vehicles) do
            if vehicle.model == vehicleModel then
                local profit_margin = (newPrice - vehicle.cost) / vehicle.cost
                local max_margin = BusinessEmpire.business_types[business.type].max_profit_margin
                
                if profit_margin > max_margin then
                    return false, string.format("Margem demasiado alta! Máximo: %.1f%%", max_margin * 100)
                end
                
                vehicle.sale_price = newPrice
                vehicle.profit_margin = profit_margin
            end
        end
    end

    TriggerClientEvent('QBCore:Notify', playerId, "💰 Preços atualizados com sucesso!", "success")
    return true
end

-- Hire employees
function BusinessEmpire.HireEmployee(playerId, businessId, targetPlayerId, position, salary)
    local Player = QBCore.Functions.GetPlayer(playerId)
    local Target = QBCore.Functions.GetPlayer(targetPlayerId)
    
    if not Player or not Target then return false end

    local business = BusinessEmpire.owned_businesses[businessId]
    if not business or business.owner_citizenid ~= Player.PlayerData.citizenid then
        return false, "Não é proprietário desta empresa"
    end

    -- Check if position is needed
    local business_type = BusinessEmpire.business_types[business.type]
    if not business_type.employees_needed[position] then
        return false, "Posição não disponível para este tipo de empresa"
    end

    -- Check if already has enough employees in this position
    local current_count = 0
    for _, emp in ipairs(business.employees) do
        if emp.position == position then
            current_count = current_count + 1
        end
    end

    if current_count >= business_type.employees_needed[position] then
        return false, "Já tem funcionários suficientes nesta posição"
    end

    -- Add employee
    table.insert(business.employees, {
        citizenid = Target.PlayerData.citizenid,
        name = Target.PlayerData.charinfo.firstname .. " " .. Target.PlayerData.charinfo.lastname,
        position = position,
        salary = salary,
        hire_date = os.time(),
        performance = 75 -- Start with 75% performance
    })

    -- Set player job
    TriggerEvent('QBCore:Server:SetJob', targetPlayerId, businessId:gsub("_", "-"), position, salary)

    TriggerClientEvent('QBCore:Notify', playerId, 
        string.format("✅ %s contratado(a) como %s!\nSalário: €%.2f/dia", 
            Target.PlayerData.charinfo.firstname, position, salary), "success")

    TriggerClientEvent('QBCore:Notify', targetPlayerId, 
        string.format("🎉 Foi contratado(a) por %s!\nCargo: %s\nSalário: €%.2f/dia", 
            business.name or "Empresa", position, salary), "success")

    return true
end

-- Utility functions
function BusinessEmpire.GetLocationById(id)
    for _, location in ipairs(BusinessEmpire.available_locations) do
        if location.id == id then
            return location
        end
    end
    return nil
end

function BusinessEmpire.IsBusinessOwned(locationId)
    return BusinessEmpire.owned_businesses[locationId] ~= nil
end

function BusinessEmpire.GetVehicleWholesaleData(model)
    -- Wholesale prices (65% of retail, mais realista)
    local wholesale_data = {
        blista = {name = "Renault Clio", wholesale_price = 10750, delivery_days = 2},
        asea = {name = "VW Golf", wholesale_price = 14300, delivery_days = 3},
        premier = {name = "Toyota Corolla", wholesale_price = 16250, delivery_days = 2},
        washington = {name = "SEAT Leon", wholesale_price = 12675, delivery_days = 2},
        oracle = {name = "BMW Série 3", wholesale_price = 24700, delivery_days = 5},
        cognoscenti = {name = "Mercedes Classe E", wholesale_price = 31200, delivery_days = 5}
    }
    return wholesale_data[model]
end

function BusinessEmpire.GetLogisticsCompanies()
    local companies = {}
    for id, business in pairs(BusinessEmpire.owned_businesses) do
        if business.type == "logistics_company" then
            table.insert(companies, {id = id, business = business})
        end
    end
    return companies
end

function BusinessEmpire.CalculateTruckSize(order)
    local total_vehicles = 0
    for _, detail in ipairs(order.order_details) do
        total_vehicles = total_vehicles + detail.quantity
    end
    
    if total_vehicles <= 3 then
        return "pequeno" -- Small truck
    elseif total_vehicles <= 8 then
        return "medio" -- Medium truck
    else
        return "grande" -- Large truck
    end
end

-- Export functions
exports('PurchaseBusiness', BusinessEmpire.PurchaseBusiness)
exports('OrderVehicles', BusinessEmpire.OrderVehicles)
exports('HireEmployee', BusinessEmpire.HireEmployee)
exports('GetOwnedBusinesses', function(citizenid) 
    local businesses = {}
    for id, business in pairs(BusinessEmpire.owned_businesses) do
        if business.owner_citizenid == citizenid then
            businesses[id] = business
        end
    end
    return businesses
end)

-- Initialize system
CreateThread(function()
    print("🏢 Sistema Empresarial Português carregado!")
    print("💼 Empresas disponíveis para compra")
    print("🚛 Sistema de logística e distribuição")
    print("👥 Gestão de funcionários")
    print("📈 Margens de lucro realistas")
end)

-- Register events
RegisterNetEvent('pt-business:purchaseBusiness', function(locationId)
    local src = source
    BusinessEmpire.PurchaseBusiness(src, locationId)
end)

RegisterNetEvent('pt-business:orderVehicles', function(businessId, orders)
    local src = source
    BusinessEmpire.OrderVehicles(src, businessId, orders)
end)

RegisterNetEvent('pt-business:hireEmployee', function(businessId, targetId, position, salary)
    local src = source
    BusinessEmpire.HireEmployee(src, businessId, targetId, position, salary)
end)
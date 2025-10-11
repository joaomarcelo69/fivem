-- 🇵🇹 Company Car Client Script
-- Realistic Portuguese company car system - client side

local QBCore = exports['qb-core']:GetCoreObject()
local PlayerData = QBCore.Functions.GetPlayerData()
local currentCompanyCar = nil
local carBlip = nil

-- Initialize client
CreateThread(function()
    while not QBCore do
        Wait(10)
    end
    PlayerData = QBCore.Functions.GetPlayerData()
end)

-- Update player data on job change
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    PlayerData = QBCore.Functions.GetPlayerData()
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(JobInfo)
    PlayerData.job = JobInfo
end)

-- Company car menu
function OpenCompanyCarMenu()
    -- Check if player is eligible
    QBCore.Functions.TriggerCallback('pt-company-cars:getEligibility', function(eligibility)
        if not eligibility.eligible then
            QBCore.Functions.Notify(eligibility.reason, "error")
            return
        end
        
        local menu = {
            {
                header = "🚗 Carros de Empresa",
                txt = string.format("Nível: %s", eligibility.level_name),
                isMenuHeader = true
            }
        }
        
        -- Add available cars
        for _, car in ipairs(eligibility.cars) do
            local carData = {
                header = string.format("%s %s", car.brand, car.name),
                txt = string.format("💰 €%d/mês | 📊 %s", car.monthly_cost, car.class),
                params = {
                    event = "pt-company-cars:requestCar",
                    args = {
                        model = car.model,
                        data = car
                    }
                }
            }
            table.insert(menu, carData)
        end
        
        -- Return car option (if has one)
        if currentCompanyCar then
            table.insert(menu, {
                header = "📦 Devolver Carro",
                txt = "Devolver carro atual à empresa",
                params = {
                    event = "pt-company-cars:returnCar"
                }
            })
        end
        
        -- Car information
        table.insert(menu, {
            header = "ℹ️ Informações",
            txt = "Ver detalhes sobre carros de empresa",
            params = {
                event = "pt-company-cars:showInfo"
            }
        })
        
        exports['qb-menu']:openMenu(menu)
    end)
end

-- Request company car
RegisterNetEvent('pt-company-cars:requestCar', function(data)
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    
    -- Find suitable spawn location
    local spawnCoords = FindNearestSpawnLocation(coords)
    if not spawnCoords then
        QBCore.Functions.Notify("❌ Não há espaço para spawnar o carro aqui", "error")
        return
    end
    
    -- Trigger server to spawn car
    TriggerServerEvent('pt-company-cars:spawnCar', data.model, spawnCoords)
end)

-- Return company car
RegisterNetEvent('pt-company-cars:returnCar', function()
    if not currentCompanyCar then
        QBCore.Functions.Notify("❌ Não tem carro de empresa ativo", "error")
        return
    end
    
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    
    if vehicle ~= currentCompanyCar then
        QBCore.Functions.Notify("❌ Tem de estar no carro de empresa para o devolver", "error")
        return
    end
    
    -- Check vehicle condition
    local engineHealth = GetVehicleEngineHealth(vehicle)
    local bodyHealth = GetVehicleBodyHealth(vehicle)
    
    local condition = "excellent"
    if engineHealth < 800 or bodyHealth < 800 then
        condition = "damaged"
    elseif engineHealth < 900 or bodyHealth < 900 then
        condition = "fair"
    end
    
    -- Return to server
    TriggerServerEvent('pt-company-cars:returnVehicle', {
        condition = condition,
        engine_health = engineHealth,
        body_health = bodyHealth,
        fuel_level = GetVehicleFuelLevel(vehicle)
    })
    
    -- Clean up client side
    if carBlip then
        RemoveBlip(carBlip)
        carBlip = nil
    end
    
    DeleteVehicle(vehicle)
    currentCompanyCar = nil
    
    QBCore.Functions.Notify("✅ Carro devolvido à empresa", "success")
end)

-- Car spawned callback
RegisterNetEvent('pt-company-cars:carSpawned', function(netId, carData)
    local vehicle = NetToVeh(netId)
    currentCompanyCar = vehicle
    
    -- Create blip for company car
    carBlip = AddBlipForEntity(vehicle)
    SetBlipSprite(carBlip, 326)
    SetBlipColour(carBlip, 3)
    SetBlipScale(carBlip, 0.8)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(string.format("🚗 %s %s", carData.brand, carData.name))
    EndTextCommandSetBlipName(carBlip)
    
    -- Set player in vehicle
    local ped = PlayerPedId()
    SetPedIntoVehicle(ped, vehicle, -1)
    
    QBCore.Functions.Notify(string.format("🚗 %s %s spawned!", carData.brand, carData.name), "success")
    
    -- Show car info
    ShowCarInfo(carData)
end)

-- Show car information
RegisterNetEvent('pt-company-cars:showInfo', function()
    QBCore.Functions.TriggerCallback('pt-company-cars:getEligibility', function(eligibility)
        if not eligibility.eligible then return end
        
        local infoText = string.format([[
🚗 <strong>Sistema de Carros de Empresa</strong>

📊 <strong>Seu Nível:</strong> %s
💰 <strong>Subsídio Combustível:</strong> €%d/mês
🏥 <strong>Seguro:</strong> %s
🔧 <strong>Manutenção:</strong> %s

<strong>Restrições:</strong>
🏠 Uso pessoal: %s
📅 Fins de semana: %s
👨‍👩‍👧‍👦 Uso familiar: %s

<strong>Benefícios fiscais aplicáveis conforme legislação portuguesa</strong>
        ]], 
            eligibility.level_name,
            eligibility.benefits.fuel_allowance,
            eligibility.benefits.insurance_premium and "✅ Incluído" or "❌ Por sua conta",
            eligibility.benefits.maintenance_covered and "✅ Coberta" or "❌ Por sua conta",
            eligibility.restrictions.personal_use and "✅ Permitido" or "❌ Proibido",
            eligibility.restrictions.weekend_use and "✅ Permitido" or "❌ Proibido",
            eligibility.restrictions.family_use and "✅ Permitido" or "❌ Proibido"
        )
        
        -- Show using qb-phone notification or similar
        TriggerEvent('qb-phone:client:CustomNotification', 
            "EMPRESA", 
            infoText, 
            "fas fa-car", 
            "#1976D2", 
            15000
        )
    end)
end)

-- Utility functions
function FindNearestSpawnLocation(coords)
    for _, location in ipairs(Config.SpawnLocations) do
        local dist = #(coords - location.coords)
        if dist < 50.0 then
            -- Check if location is clear
            if IsSpawnPointClear(location.coords, 3.0) then
                return {
                    x = location.coords.x,
                    y = location.coords.y,
                    z = location.coords.z,
                    heading = location.heading
                }
            end
        end
    end
    
    -- Fallback: find clear area near player
    return FindClearSpawnPoint(coords)
end

function IsSpawnPointClear(coords, radius)
    local vehicles = GetGamePool('CVehicle')
    for _, vehicle in ipairs(vehicles) do
        local vehCoords = GetEntityCoords(vehicle)
        if #(coords - vehCoords) < radius then
            return false
        end
    end
    return true
end

function FindClearSpawnPoint(coords)
    for i = 1, 10 do
        local angle = math.random() * 360
        local distance = math.random(5, 15)
        local x = coords.x + math.cos(angle) * distance
        local y = coords.y + math.sin(angle) * distance
        local z = coords.z
        
        local testCoords = vector3(x, y, z)
        if IsSpawnPointClear(testCoords, 3.0) then
            return {
                x = x,
                y = y,
                z = z,
                heading = math.random(0, 360)
            }
        end
    end
    
    return nil
end

function ShowCarInfo(carData)
    local infoText = string.format([[
🚗 <strong>%s %s</strong>

💰 Custo mensal: €%d
📊 Categoria: %s
⛽ Combustível: %s
🔧 Manutenção: %s

<em>Desfrute responsavelmente do seu carro de empresa!</em>
    ]], 
        carData.brand, 
        carData.name,
        carData.monthly_cost,
        carData.class,
        carData.fuel_allowance and string.format("€%d/mês", carData.fuel_allowance) or "Por sua conta",
        carData.maintenance_covered and "Coberta pela empresa" or "Por sua conta"
    )
    
    TriggerEvent('qb-phone:client:CustomNotification', 
        "CARRO EMPRESA", 
        infoText, 
        "fas fa-car", 
        "#4CAF50", 
        10000
    )
end

-- Command to open company car menu
RegisterCommand('carroempresa', function()
    OpenCompanyCarMenu()
end, false)

-- Key mapping
RegisterKeyMapping('carroempresa', 'Abrir Menu Carros Empresa', 'keyboard', 'F7')

-- Monitor vehicle health and restrictions
CreateThread(function()
    while true do
        if currentCompanyCar then
            local ped = PlayerPedId()
            local vehicle = GetVehiclePedIsIn(ped, false)
            
            if vehicle == currentCompanyCar then
                -- Check vehicle health
                local engineHealth = GetVehicleEngineHealth(vehicle)
                local bodyHealth = GetVehicleBodyHealth(vehicle)
                
                if engineHealth < 300 then
                    QBCore.Functions.Notify("🔧 Motor gravemente danificado! Contacte a manutenção", "error")
                elseif engineHealth < 500 then
                    QBCore.Functions.Notify("⚠️ Motor necessita reparação", "warning")
                end
                
                -- Check fuel level
                local fuelLevel = GetVehicleFuelLevel(vehicle)
                if fuelLevel < 10 then
                    QBCore.Functions.Notify("⛽ Combustível muito baixo!", "warning")
                end
            end
        end
        
        Wait(30000) -- Check every 30 seconds
    end
end)

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        if currentCompanyCar then
            DeleteVehicle(currentCompanyCar)
        end
        if carBlip then
            RemoveBlip(carBlip)
        end
    end
end)
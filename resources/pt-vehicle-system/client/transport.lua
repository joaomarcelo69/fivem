-- 🇵🇹 Portuguese Vehicle System - Transport Client
-- Taxi & Uber interface

local QBCore = exports['qb-core']:GetCoreObject()
local PlayerData = QBCore.Functions.GetPlayerData()

-- UI state
local currentRide = nil
local driverMode = false
local transportMenu = nil

-- Phone integration for ride-sharing apps
RegisterNetEvent('pt-transport:openApp', function(app_name)
    if app_name == "uber" then
        OpenUberApp()
    elseif app_name == "bolt" then
        OpenBoltApp()
    elseif app_name == "taxi" then
        OpenTaxiApp()
    end
end)

-- Uber-style app interface
function OpenUberApp()
    local menu = {
        {
            header = "🚗 Uber Portugal",
            txt = "Escolha o seu tipo de viagem",
            isMenuHeader = true
        },
        {
            header = "🚙 UberX",
            txt = "Viagens económicas e confiáveis<br>Base: €2.50 + €0.60/km",
            params = {
                event = "pt-transport:selectDestination",
                args = {service = "uber", type = "UberX"}
            }
        },
        {
            header = "💼 Uber Comfort", 
            txt = "Carros mais espaçosos e confortáveis<br>Base: €4.00 + €0.90/km",
            params = {
                event = "pt-transport:selectDestination",
                args = {service = "uber", type = "Uber Comfort"}
            }
        },
        {
            header = "🌱 Uber Green",
            txt = "Viagens eco-friendly (híbridos/elétricos)<br>Base: €2.80 + €0.65/km",
            params = {
                event = "pt-transport:selectDestination", 
                args = {service = "uber", type = "Uber Green"}
            }
        },
        {
            header = "👨‍💼 Tornar-me Motorista",
            txt = "Ganhe dinheiro a conduzir",
            params = {
                event = "pt-transport:becomeDriver",
                args = {service = "uber"}
            }
        },
        {
            header = "⬅️ Fechar",
            params = {
                event = "qb-menu:client:closeMenu"
            }
        }
    }
    
    exports['qb-menu']:openMenu(menu)
end

-- Bolt app interface
function OpenBoltApp()
    local menu = {
        {
            header = "⚡ Bolt Portugal",
            txt = "Viagens rápidas e acessíveis",
            isMenuHeader = true
        },
        {
            header = "🚗 Bolt",
            txt = "O seu meio de transporte quotidiano<br>Base: €2.30 + €0.55/km",
            params = {
                event = "pt-transport:selectDestination",
                args = {service = "bolt", type = "Bolt"}
            }
        },
        {
            header = "✨ Bolt Premium",
            txt = "Viagens de luxo com carros premium<br>Base: €3.50 + €0.85/km",
            params = {
                event = "pt-transport:selectDestination",
                args = {service = "bolt", type = "Bolt Premium"}
            }
        },
        {
            header = "👨‍💼 Tornar-me Motorista",
            txt = "Conduza com a Bolt",
            params = {
                event = "pt-transport:becomeDriver",
                args = {service = "bolt"}
            }
        },
        {
            header = "⬅️ Fechar",
            params = {
                event = "qb-menu:client:closeMenu"
            }
        }
    }
    
    exports['qb-menu']:openMenu(menu)
end

-- Traditional taxi call
function OpenTaxiApp()
    local menu = {
        {
            header = "🚕 Táxi Portugal",
            txt = "Serviço tradicional de táxi",
            isMenuHeader = true
        },
        {
            header = "📞 Chamar Táxi de Lisboa",
            txt = "211 234 567<br>Base: €3.50 + €0.75/km",
            params = {
                event = "pt-transport:callTaxi",
                args = {company = "lisboa"}
            }
        },
        {
            header = "📞 Chamar Táxi do Porto",
            txt = "223 456 789<br>Base: €3.25 + €0.70/km",
            params = {
                event = "pt-transport:callTaxi",
                args = {company = "porto"}
            }
        },
        {
            header = "📞 Chamar Táxi de Coimbra",
            txt = "239 876 543<br>Base: €3.00 + €0.65/km",
            params = {
                event = "pt-transport:callTaxi",
                args = {company = "coimbra"}
            }
        },
        {
            header = "⬅️ Fechar",
            params = {
                event = "qb-menu:client:closeMenu"
            }
        }
    }
    
    exports['qb-menu']:openMenu(menu)
end

-- Select destination
RegisterNetEvent('pt-transport:selectDestination', function(data)
    exports['qb-menu']:closeMenu()
    
    QBCore.Functions.Notify("📍 Marque o seu destino no mapa", "primary", 5000)
    
    -- Open map for destination selection
    local input = exports['qb-input']:ShowInput({
        header = "Destino",
        submitText = "Confirmar",
        inputs = {
            {
                text = "Digite o destino ou use o mapa",
                name = "destination",
                type = "text",
                isRequired = true,
                placeholder = "Ex: Aeroporto, Centro Comercial..."
            }
        }
    })
    
    if input and input.destination then
        local playerCoords = GetEntityCoords(PlayerPedId())
        
        -- For demo purposes, generate a random destination
        local destinations = {
            {name = "Aeroporto", coords = {x = -1037.5, y = -2893.6, z = 13.9}},
            {name = "Centro Comercial", coords = {x = -623.8, y = -236.7, z = 38.1}},
            {name = "Hospital", coords = {x = 1151.4, y = -1529.9, z = 35.4}},
            {name = "Estação", coords = {x = -537.8, y = -2225.2, z = 6.4}},
            {name = "Universidade", coords = {x = -1600.2, y = 205.3, z = 59.2}}
        }
        
        local destination = destinations[math.random(#destinations)]
        RequestRide(playerCoords, destination.coords, data.service, data.type)
    end
end)

-- Request a ride
function RequestRide(pickup, destination, service, ride_type)
    TriggerServerEvent('pt-transport:requestRide', pickup, destination, service, ride_type)
    QBCore.Functions.Notify("🚗 A procurar motorista...", "primary", 3000)
end

-- Call traditional taxi
RegisterNetEvent('pt-transport:callTaxi', function(data)
    exports['qb-menu']:closeMenu()
    
    local playerCoords = GetEntityCoords(PlayerPedId())
    local destination = {x = playerCoords.x + math.random(-1000, 1000), y = playerCoords.y + math.random(-1000, 1000), z = playerCoords.z}
    
    TriggerServerEvent('pt-transport:requestRide', playerCoords, destination, "taxi", data.company)
    QBCore.Functions.Notify("📞 A chamar táxi...", "primary", 3000)
end)

-- Become driver
RegisterNetEvent('pt-transport:becomeDriver', function(data)
    exports['qb-menu']:closeMenu()
    
    if PlayerData.job.name ~= "taxi" and PlayerData.job.name ~= "uber" then
        QBCore.Functions.Notify("❌ Precisa de ter emprego como motorista!", "error")
        return
    end
    
    driverMode = not driverMode
    
    if driverMode then
        QBCore.Functions.Notify("🚗 Modo motorista ativado! Vai receber pedidos de corridas.", "success")
        TriggerServerEvent('pt-transport:setDriverAvailable', true)
    else
        QBCore.Functions.Notify("⏹️ Modo motorista desativado.", "primary")
        TriggerServerEvent('pt-transport:setDriverAvailable', false)
    end
end)

-- Ride status updates
RegisterNetEvent('pt-transport:rideRequested', function(data)
    currentRide = data
    QBCore.Functions.Notify(
        string.format("🚗 Motorista encontrado: %s\n⭐ %.1f estrelas\n💰 ~€%.2f\n⏱️ ETA: %d min", 
            data.driver_name, data.driver_rating, data.estimated_price, data.eta), 
        "success", 8000
    )
end)

RegisterNetEvent('pt-transport:rideAccepted', function(data)
    QBCore.Functions.Notify(
        string.format("✅ %s aceitou a sua corrida!\n⏱️ Chegada em ~%d minutos", 
            data.driver_name, data.eta), 
        "success", 6000
    )
end)

RegisterNetEvent('pt-transport:driverArrived', function(data)
    QBCore.Functions.Notify(
        string.format("📍 %s chegou!\nO seu motorista está à sua espera.", 
            data.driver_name), 
        "primary", 5000
    )
    
    PlaySoundFrontend(-1, "Text_Arrive_Tone", "Phone_SoundSet_Default", 1)
end)

-- Driver-side: New ride request
RegisterNetEvent('pt-transport:newRideRequest', function(data)
    if not driverMode then return end
    
    PlaySoundFrontend(-1, "Menu_Accept", "Phone_SoundSet_Default", 1)
    
    local alert = exports['qb-input']:ShowInput({
        header = "🚗 Novo Pedido de Corrida",
        submitText = "Aceitar",
        inputs = {
            {
                text = "Passageiro: " .. data.passenger_name,
                name = "passenger",
                type = "text",
                isRequired = false
            },
            {
                text = string.format("Preço estimado: €%.2f", data.estimated_price),
                name = "price",
                type = "text",
                isRequired = false
            },
            {
                text = string.format("Distância até pickup: %.1f km", data.distance / 1000),
                name = "distance",
                type = "text",
                isRequired = false
            },
            {
                text = "Aceitar corrida? (sim/não)",
                name = "accept",
                type = "text",
                isRequired = true
            }
        }
    })
    
    if alert and alert.accept and alert.accept:lower() == "sim" then
        TriggerServerEvent('pt-transport:acceptRide', data.ride_id)
        QBCore.Functions.Notify("✅ Corrida aceite! Dirija-se ao passageiro.", "success")
        
        -- Set GPS to pickup location
        SetNewWaypoint(data.pickup_coords.x, data.pickup_coords.y)
    end
end)

-- Commands for testing
RegisterCommand('uber', function()
    OpenUberApp()
end, false)

RegisterCommand('bolt', function()
    OpenBoltApp()
end, false)

RegisterCommand('taxi', function()
    OpenTaxiApp()
end, false)

RegisterCommand('driver', function()
    if PlayerData.job.name == "taxi" or PlayerData.job.name == "uber" then
        TriggerEvent('pt-transport:becomeDriver', {})
    else
        QBCore.Functions.Notify("❌ Precisa de ser motorista de táxi ou Uber!", "error")
    end
end, false)

-- Player data updates
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    PlayerData = QBCore.Functions.GetPlayerData()
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    PlayerData = {}
    driverMode = false
end)

RegisterNetEvent('QBCore:Player:SetPlayerData', function(val)
    PlayerData = val
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(JobInfo)
    PlayerData.job = JobInfo
    
    -- Auto-disable driver mode if job changes
    if JobInfo.name ~= "taxi" and JobInfo.name ~= "uber" and driverMode then
        driverMode = false
        TriggerServerEvent('pt-transport:setDriverAvailable', false)
        QBCore.Functions.Notify("⏹️ Modo motorista desativado (mudou de emprego)", "primary")
    end
end)
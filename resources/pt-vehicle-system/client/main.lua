-- 🇵🇹 Portuguese Vehicle System - Client
-- Car dealers, rentals, and transport services

local QBCore = exports['qb-core']:GetCoreObject()
local PlayerData = QBCore.Functions.GetPlayerData()

-- Current UI state
local currentMenu = nil
local currentStand = nil
local currentRental = nil
local previewVehicle = nil

-- Get stands and rental data from server
local stands = exports['pt-vehicle-system']:GetStands()
local rentalCompanies = exports['pt-vehicle-system']:GetRentalCompanies()

-- Create NPCs and interaction points
CreateThread(function()
    Wait(1000)
    
    -- Create dealership NPCs
    for i, stand in ipairs(stands) do
        -- Create NPC
        local npc = CreatePed(4, GetHashKey(stand.npc_model), stand.coords.x, stand.coords.y, stand.coords.z - 1.0, stand.coords.w, false, true)
        SetEntityInvincible(npc, true)
        SetBlockingOfNonTemporaryEvents(npc, true)
        FreezeEntityPosition(npc, true)
        
        -- Create interaction zone
        exports['qb-target']:AddTargetEntity(npc, {
            options = {
                {
                    icon = 'fas fa-car',
                    label = stand.name .. ' - Ver Carros',
                    action = function()
                        OpenDealershipMenu(i)
                    end
                }
            },
            distance = 3.0
        })
        
        -- Create blip
        local blip = AddBlipForCoord(stand.coords.x, stand.coords.y, stand.coords.z)
        SetBlipSprite(blip, 326)
        SetBlipColour(blip, 3)
        SetBlipScale(blip, 0.8)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(stand.name)
        EndTextCommandSetBlipName(blip)
    end
    
    -- Create rental company NPCs
    for i, company in ipairs(rentalCompanies) do
        for j, location in ipairs(company.locations) do
            -- Create NPC
            local npc = CreatePed(4, GetHashKey(company.npc_model), location.coords.x, location.coords.y, location.coords.z - 1.0, location.coords.w, false, true)
            SetEntityInvincible(npc, true)
            SetBlockingOfNonTemporaryEvents(npc, true)
            FreezeEntityPosition(npc, true)
            
            -- Create interaction zone
            exports['qb-target']:AddTargetEntity(npc, {
                options = {
                    {
                        icon = 'fas fa-key',
                        label = company.name .. ' - Alugar Carro',
                        action = function()
                            OpenRentalMenu(i, j)
                        end
                    }
                },
                distance = 3.0
            })
            
            -- Create blip
            local blip = AddBlipForCoord(location.coords.x, location.coords.y, location.coords.z)
            SetBlipSprite(blip, 595)
            SetBlipColour(blip, 5)
            SetBlipScale(blip, 0.7)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(company.name .. " - " .. location.name)
            EndTextCommandSetBlipName(blip)
        end
    end
    
    print("🚗 NPCs de stands e rent-a-car criados!")
end)

-- Dealership menu
function OpenDealershipMenu(standId)
    local stand = stands[standId]
    currentStand = standId
    
    local menu = {
        {
            header = stand.name,
            txt = stand.specialty .. " | " .. stand.location,
            isMenuHeader = true
        }
    }
    
    -- Get available vehicles for this stand
    QBCore.Functions.TriggerCallback('pt-vehicles:getStandVehicles', function(vehicles)
        for _, vehicle in ipairs(vehicles) do
            table.insert(menu, {
                header = vehicle.name,
                txt = string.format("Novo: €%.2f | Usado: €%.2f<br>%s | %s", 
                    vehicle.price_new, vehicle.price_used, vehicle.category, vehicle.fuel_type),
                params = {
                    event = "pt-vehicles:previewVehicle",
                    args = {
                        model = vehicle.model,
                        standId = standId,
                        vehicleData = vehicle
                    }
                }
            })
        end
        
        table.insert(menu, {
            header = "⬅️ Fechar",
            params = {
                event = "qb-menu:client:closeMenu"
            }
        })
        
        exports['qb-menu']:openMenu(menu)
    end, standId)
end

-- Vehicle preview
RegisterNetEvent('pt-vehicles:previewVehicle', function(data)
    -- Delete previous preview
    if previewVehicle then
        DeleteEntity(previewVehicle)
    end
    
    local stand = stands[data.standId]
    local coords = vector3(stand.coords.x + 5.0, stand.coords.y + 5.0, stand.coords.z)
    
    -- Spawn preview vehicle
    QBCore.Functions.SpawnVehicle(data.model, function(vehicle)
        previewVehicle = vehicle
        SetEntityCoords(vehicle, coords.x, coords.y, coords.z)
        SetEntityHeading(vehicle, stand.coords.w + 90.0)
        FreezeEntityPosition(vehicle, true)
        SetEntityInvincible(vehicle, true)
        
        -- Open purchase menu
        OpenPurchaseMenu(data.vehicleData, data.standId)
    end, coords, true)
end)

-- Purchase menu
function OpenPurchaseMenu(vehicle, standId)
    local menu = {
        {
            header = "💰 Comprar " .. vehicle.name,
            txt = "Escolha o tipo de compra",
            isMenuHeader = true
        },
        {
            header = "🆕 Novo - €" .. vehicle.price_new,
            txt = "Veículo novo com garantia<br>+ IVA (23%) + IUC",
            params = {
                event = "pt-vehicles:confirmPurchase",
                args = {
                    model = vehicle.model,
                    standId = standId,
                    isUsed = false,
                    price = vehicle.price_new
                }
            }
        },
        {
            header = "🔄 Usado - €" .. vehicle.price_used,
            txt = "Veículo usado em bom estado<br>+ IVA (23%) + IUC",
            params = {
                event = "pt-vehicles:confirmPurchase",
                args = {
                    model = vehicle.model,
                    standId = standId,
                    isUsed = true,
                    price = vehicle.price_used
                }
            }
        },
        {
            header = "⬅️ Voltar",
            params = {
                event = "pt-vehicles:backToStand",
                args = {standId = standId}
            }
        }
    }
    
    exports['qb-menu']:openMenu(menu)
end

-- Confirm purchase
RegisterNetEvent('pt-vehicles:confirmPurchase', function(data)
    -- Calculate total with taxes
    local iva = data.price * 0.23
    local iuc = 65 -- Default IUC
    local total = data.price + iva + iuc
    
    local alert = exports['qb-input']:ShowInput({
        header = "Confirmar Compra",
        submitText = "Comprar",
        inputs = {
            {
                text = string.format("Preço: €%.2f", data.price),
                name = "price",
                type = "text",
                isRequired = false,
                default = string.format("IVA: €%.2f | IUC: €%.2f", iva, iuc)
            },
            {
                text = string.format("Total: €%.2f", total),
                name = "total",
                type = "text", 
                isRequired = false
            },
            {
                text = "Confirmar compra? (sim/não)",
                name = "confirm",
                type = "text",
                isRequired = true
            }
        }
    })
    
    if alert and alert.confirm and alert.confirm:lower() == "sim" then
        TriggerServerEvent('pt-vehicles:purchaseVehicle', data.model, data.standId, data.isUsed)
        exports['qb-menu']:closeMenu()
        
        -- Clean up preview
        if previewVehicle then
            DeleteEntity(previewVehicle)
            previewVehicle = nil
        end
    end
end)

-- Rental menu
function OpenRentalMenu(companyId, locationId)
    local company = rentalCompanies[companyId]
    local location = company.locations[locationId]
    currentRental = {company = companyId, location = locationId}
    
    local menu = {
        {
            header = company.name,
            txt = location.name,
            isMenuHeader = true
        }
    }
    
    -- Add fleet categories
    for category, vehicles in pairs(company.fleet) do
        table.insert(menu, {
            header = "📋 " .. string.upper(category:sub(1,1)) .. category:sub(2),
            txt = #vehicles .. " veículos disponíveis",
            params = {
                event = "pt-vehicles:showRentalCategory",
                args = {
                    companyId = companyId,
                    locationId = locationId,
                    category = category
                }
            }
        })
    end
    
    table.insert(menu, {
        header = "⬅️ Fechar",
        params = {
            event = "qb-menu:client:closeMenu"
        }
    })
    
    exports['qb-menu']:openMenu(menu)
end

-- Show rental category
RegisterNetEvent('pt-vehicles:showRentalCategory', function(data)
    local company = rentalCompanies[data.companyId]
    local vehicles = company.fleet[data.category]
    
    local menu = {
        {
            header = company.name .. " - " .. data.category:upper(),
            txt = "Escolha o seu veículo",
            isMenuHeader = true
        }
    }
    
    for _, vehicle in ipairs(vehicles) do
        table.insert(menu, {
            header = vehicle.name,
            txt = string.format("€%.2f/dia + seguro (€8/dia)", vehicle.price_day),
            params = {
                event = "pt-vehicles:selectRentalDuration",
                args = {
                    companyId = data.companyId,
                    locationId = data.locationId,
                    vehicle = vehicle
                }
            }
        })
    end
    
    table.insert(menu, {
        header = "⬅️ Voltar",
        params = {
            event = "pt-vehicles:backToRental",
            args = {companyId = data.companyId, locationId = data.locationId}
        }
    })
    
    exports['qb-menu']:openMenu(menu)
end)

-- Select rental duration
RegisterNetEvent('pt-vehicles:selectRentalDuration', function(data)
    local alert = exports['qb-input']:ShowInput({
        header = "Alugar " .. data.vehicle.name,
        submitText = "Alugar",
        inputs = {
            {
                text = string.format("Preço: €%.2f/dia", data.vehicle.price_day),
                name = "info",
                type = "text",
                isRequired = false,
                default = "Seguro incluído: €8/dia"
            },
            {
                text = "Quantos dias?",
                name = "days",
                type = "number",
                isRequired = true,
                default = 1
            }
        }
    })
    
    if alert and alert.days then
        local days = tonumber(alert.days)
        if days and days > 0 and days <= 30 then
            local daily_cost = data.vehicle.price_day + 8 -- Include insurance
            local total_cost = daily_cost * days
            
            -- Confirm rental
            local confirm = exports['qb-input']:ShowInput({
                header = "Confirmar Aluguer",
                submitText = "Confirmar",
                inputs = {
                    {
                        text = string.format("Total: €%.2f (%d dias)", total_cost, days),
                        name = "total",
                        type = "text",
                        isRequired = false
                    },
                    {
                        text = "Confirmar aluguer? (sim/não)",
                        name = "confirm",
                        type = "text",
                        isRequired = true
                    }
                }
            })
            
            if confirm and confirm.confirm and confirm.confirm:lower() == "sim" then
                TriggerServerEvent('pt-vehicles:rentVehicle', data.vehicle.model, data.companyId, data.locationId, days)
                exports['qb-menu']:closeMenu()
            end
        else
            QBCore.Functions.Notify("Período inválido! (1-30 dias)", "error")
        end
    end
end)

-- Back navigation events
RegisterNetEvent('pt-vehicles:backToStand', function(data)
    if previewVehicle then
        DeleteEntity(previewVehicle)
        previewVehicle = nil
    end
    OpenDealershipMenu(data.standId)
end)

RegisterNetEvent('pt-vehicles:backToRental', function(data)
    OpenRentalMenu(data.companyId, data.locationId)
end)

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resource)
    if GetCurrentResourceName() == resource then
        if previewVehicle then
            DeleteEntity(previewVehicle)
        end
    end
end)

-- Player data update
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    PlayerData = QBCore.Functions.GetPlayerData()
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    PlayerData = {}
end)

RegisterNetEvent('QBCore:Player:SetPlayerData', function(val)
    PlayerData = val
end)
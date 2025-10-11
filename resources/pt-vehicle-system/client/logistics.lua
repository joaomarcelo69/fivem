-- 🇵🇹 Portuguese Logistics Client
-- Truck driving and delivery interface

local QBCore = exports['qb-core']:GetCoreObject()
local PlayerData = QBCore.Functions.GetPlayerData()

-- Logistics state
local currentDeliveryJob = nil
local deliveryTruck = nil
local deliveryRoute = nil
local deliveryBlips = {}
local isOnDelivery = false

-- Create logistics company locations
CreateThread(function()
    Wait(1000)
    
    local logisticsLocations = {
        {
            name = "Transportes Paulo Almeida",
            coords = {x = -2000.0, y = -1500.0, z = 15.0},
            blip_color = 17
        },
        {
            name = "Rodoviária Nacional",
            coords = {x = -1800.0, y = -1200.0, z = 15.0},
            blip_color = 17
        },
        {
            name = "Transportes J. Amaral",
            coords = {x = -1900.0, y = -1300.0, z = 15.0},
            blip_color = 17
        },
        {
            name = "Luís Simões",
            coords = {x = -1750.0, y = -1100.0, z = 15.0},
            blip_color = 17
        }
    }
    
    -- Create logistics company blips and NPCs
    for _, location in ipairs(logisticsLocations) do
        -- Create NPC
        local npc = CreatePed(4, GetHashKey("s_m_m_trucker_01"), location.coords.x, location.coords.y, location.coords.z - 1.0, 0.0, false, true)
        SetEntityInvincible(npc, true)
        SetBlockingOfNonTemporaryEvents(npc, true)
        FreezeEntityPosition(npc, true)
        
        -- Create interaction
        exports['qb-target']:AddTargetEntity(npc, {
            options = {
                {
                    icon = 'fas fa-truck',
                    label = 'Trabalhos de Logística',
                    action = function()
                        OpenLogisticsMenu()
                    end,
                    job = {"logistics", "trucker"}
                },
                {
                    icon = 'fas fa-id-card',
                    label = 'Inscrever-se como Motorista',
                    action = function()
                        RegisterAsTrucker()
                    end
                }
            },
            distance = 3.0
        })
        
        -- Create blip
        local blip = AddBlipForCoord(location.coords.x, location.coords.y, location.coords.z)
        SetBlipSprite(blip, 477) -- Truck icon
        SetBlipColour(blip, location.blip_color)
        SetBlipScale(blip, 0.8)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("🚛 " .. location.name)
        EndTextCommandSetBlipName(blip)
    end
end)

-- Open logistics menu
function OpenLogisticsMenu()
    if PlayerData.job.name ~= "logistics" and PlayerData.job.name ~= "trucker" then
        QBCore.Functions.Notify("❌ Precisa de ser motorista de camiões!", "error")
        return
    end
    
    QBCore.Functions.TriggerCallback('pt-logistics:getAvailableJobs', function(jobs)
        local menu = {
            {
                header = "🚛 Central de Logística",
                txt = "Trabalhos de distribuição disponíveis",
                isMenuHeader = true
            }
        }
        
        if #jobs > 0 then
            for _, job in ipairs(jobs) do
                local urgencyText = {
                    normal = "Normal",
                    urgent = "Urgente ⚡",
                    express = "Expresso 🚀"
                }
                
                table.insert(menu, {
                    header = string.format("🚚 %s → %s", job.pickup, job.delivery),
                    txt = string.format("%d veículos | %s | %.0f km\n💰 €%.2f | %s",
                        job.vehicles, job.truck, job.distance, job.payment, urgencyText[job.urgency] or "Normal"),
                    params = {
                        event = "pt-logistics:acceptJob",
                        args = {jobId = job.id}
                    }
                })
            end
        else
            table.insert(menu, {
                header = "📭 Sem trabalhos disponíveis",
                txt = "Volte mais tarde",
                isMenuHeader = true
            })
        end
        
        if currentDeliveryJob then
            table.insert(menu, {
                header = "📦 Trabalho Atual",
                txt = "Ver detalhes do trabalho em curso",
                params = {
                    event = "pt-logistics:showCurrentJob"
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
    end)
end

-- Accept delivery job
RegisterNetEvent('pt-logistics:acceptJob', function(data)
    exports['qb-menu']:closeMenu()
    
    if currentDeliveryJob then
        QBCore.Functions.Notify("❌ Já tem um trabalho ativo!", "error")
        return
    end
    
    TriggerServerEvent('pt-logistics:acceptJob', data.jobId)
end)

-- New delivery job notification
RegisterNetEvent('pt-logistics:newDeliveryJob', function(data)
    if PlayerData.job.name ~= "logistics" and PlayerData.job.name ~= "trucker" then
        return
    end
    
    PlaySoundFrontend(-1, "Menu_Accept", "Phone_SoundSet_Default", 1)
    
    QBCore.Functions.Notify(
        string.format("🚛 Novo trabalho disponível!\n%s → %s\n💰 €%.2f", 
            data.pickup, data.delivery, data.payment), 
        "primary", 5000)
end)

-- Set delivery truck
RegisterNetEvent('pt-logistics:setDeliveryTruck', function(vehicle, job)
    deliveryTruck = vehicle
    currentDeliveryJob = job
    isOnDelivery = true
    
    -- Give keys to player
    TriggerEvent('vehiclekeys:client:SetOwner', QBCore.Functions.GetPlate(vehicle))
    
    QBCore.Functions.Notify("🔑 Camião atribuído! Dirija-se ao ponto de recolha.", "success")
end)

-- Set delivery route
RegisterNetEvent('pt-logistics:setDeliveryRoute', function(job)
    deliveryRoute = job
    
    -- Create pickup blip
    ClearDeliveryBlips()
    
    local pickupBlip = AddBlipForCoord(-2000.0, -1500.0, 15.0) -- Placeholder coords
    SetBlipSprite(pickupBlip, 478) -- Pickup
    SetBlipColour(pickupBlip, 2) -- Green
    SetBlipScale(pickupBlip, 1.0)
    SetBlipRoute(pickupBlip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("📦 Recolha: " .. job.pickup_location)
    EndTextCommandSetBlipName(pickupBlip)
    
    table.insert(deliveryBlips, pickupBlip)
    
    -- Set GPS
    SetNewWaypoint(-2000.0, -1500.0)
    
    QBCore.Functions.Notify("📍 GPS definido para ponto de recolha!", "primary")
end)

-- Show current job details
RegisterNetEvent('pt-logistics:showCurrentJob', function()
    if not currentDeliveryJob then
        QBCore.Functions.Notify("❌ Sem trabalho ativo!", "error")
        return
    end
    
    exports['qb-menu']:closeMenu()
    
    local job = currentDeliveryJob
    local statusText = {
        assigned = "Atribuído - Dirija-se à recolha",
        pickup = "Recolha - Carregue os veículos",
        delivery = "Entrega - Dirija-se ao destino",
        unloading = "Descarga - Descarregue os veículos"
    }
    
    local info = exports['qb-input']:ShowInput({
        header = "🚛 Trabalho Atual",
        submitText = "Fechar",
        inputs = {
            {
                text = "Recolha: " .. job.pickup_location,
                name = "pickup",
                type = "text",
                isRequired = false
            },
            {
                text = "Entrega: " .. job.delivery_location,
                name = "delivery",
                type = "text",
                isRequired = false
            },
            {
                text = string.format("Distância: %.0f km", job.distance_km),
                name = "distance",
                type = "text",
                isRequired = false
            },
            {
                text = string.format("Pagamento: €%.2f", job.price),
                name = "payment",
                type = "text",
                isRequired = false
            },
            {
                text = statusText[job.status] or "Em progresso",
                name = "status",
                type = "text",
                isRequired = false
            }
        }
    })
end)

-- Register as trucker
function RegisterAsTrucker()
    if PlayerData.job.name == "logistics" or PlayerData.job.name == "trucker" then
        QBCore.Functions.Notify("✅ Já é motorista registado!", "success")
        return
    end
    
    local input = exports['qb-input']:ShowInput({
        header = "Registo de Motorista",
        submitText = "Registar",
        inputs = {
            {
                text = "Nome completo",
                name = "name",
                type = "text",
                isRequired = true,
                default = PlayerData.charinfo.firstname .. " " .. PlayerData.charinfo.lastname
            },
            {
                text = "Anos de experiência",
                name = "experience",
                type = "number",
                isRequired = true,
                default = 0
            },
            {
                text = "Tipo de carta (C1/C/C+E)",
                name = "license",
                type = "text",
                isRequired = true,
                default = "C1"
            }
        }
    })
    
    if input and input.name and input.experience and input.license then
        -- Register player as trucker
        TriggerServerEvent('pt-logistics:registerTrucker', {
            name = input.name,
            experience = tonumber(input.experience),
            license = input.license
        })
        
        QBCore.Functions.Notify("✅ Registado como motorista! Pode agora aceitar trabalhos.", "success")
    end
end

-- Clear delivery blips
function ClearDeliveryBlips()
    for _, blip in ipairs(deliveryBlips) do
        RemoveBlip(blip)
    end
    deliveryBlips = {}
end

-- Delivery progress tracking
CreateThread(function()
    while true do
        Wait(1000)
        
        if isOnDelivery and currentDeliveryJob and deliveryTruck then
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            
            -- Check if at pickup location
            if currentDeliveryJob.status == "assigned" then
                local pickupCoords = vector3(-2000.0, -1500.0, 15.0) -- Placeholder
                local distance = #(playerCoords - pickupCoords)
                
                if distance < 10.0 then
                    -- Arrived at pickup
                    currentDeliveryJob.status = "pickup"
                    QBCore.Functions.Notify("📦 Chegou ao ponto de recolha! Carregue os veículos.", "primary")
                    
                    -- Update blip to delivery location
                    ClearDeliveryBlips()
                    local deliveryBlip = AddBlipForCoord(-1800.0, -1200.0, 15.0) -- Placeholder
                    SetBlipSprite(deliveryBlip, 479) -- Delivery
                    SetBlipColour(deliveryBlip, 1) -- Red
                    SetBlipScale(deliveryBlip, 1.0)
                    SetBlipRoute(deliveryBlip, true)
                    BeginTextCommandSetBlipName("STRING")
                    AddTextComponentString("🚚 Entrega: " .. currentDeliveryJob.delivery_location)
                    EndTextCommandSetBlipName(deliveryBlip)
                    
                    table.insert(deliveryBlips, deliveryBlip)
                    
                    -- Simulate loading time
                    CreateThread(function()
                        Wait(5000) -- 5 seconds loading
                        currentDeliveryJob.status = "delivery"
                        QBCore.Functions.Notify("✅ Veículos carregados! Dirija-se ao destino.", "success")
                        SetNewWaypoint(-1800.0, -1200.0)
                    end)
                end
            end
            
            -- Check if at delivery location
            if currentDeliveryJob.status == "delivery" then
                local deliveryCoords = vector3(-1800.0, -1200.0, 15.0) -- Placeholder
                local distance = #(playerCoords - deliveryCoords)
                
                if distance < 10.0 then
                    -- Arrived at delivery
                    currentDeliveryJob.status = "unloading"
                    QBCore.Functions.Notify("🏁 Chegou ao destino! Descarregue os veículos.", "primary")
                    
                    -- Simulate unloading
                    CreateThread(function()
                        Wait(8000) -- 8 seconds unloading
                        
                        -- Complete delivery
                        TriggerServerEvent('pt-logistics:completeDelivery', currentDeliveryJob.job_id or "UNKNOWN")
                        
                        -- Clean up
                        currentDeliveryJob = nil
                        deliveryTruck = nil
                        deliveryRoute = nil
                        isOnDelivery = false
                        ClearDeliveryBlips()
                        
                        QBCore.Functions.Notify("🎉 Entrega concluída com sucesso!", "success")
                    end)
                end
            end
        end
    end
end)

-- Commands
RegisterCommand('logistics', function()
    OpenLogisticsMenu()
end, false)

RegisterCommand('delivery', function()
    if currentDeliveryJob then
        TriggerEvent('pt-logistics:showCurrentJob')
    else
        QBCore.Functions.Notify("❌ Sem trabalho ativo!", "error")
    end
end, false)

-- Player data updates
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    PlayerData = QBCore.Functions.GetPlayerData()
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    PlayerData = {}
    currentDeliveryJob = nil
    isOnDelivery = false
    ClearDeliveryBlips()
end)

RegisterNetEvent('QBCore:Player:SetPlayerData', function(val)
    PlayerData = val
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(JobInfo)
    PlayerData.job = JobInfo
end)
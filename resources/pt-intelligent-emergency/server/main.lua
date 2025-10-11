-- 🇵🇹 Intelligent Emergency Response System
-- Prioritizes player roleplay over NPCs

local QBCore = exports['qb-core']:GetCoreObject()

local EmergencyResponse = {
    -- Active emergency services players
    active_services = {
        bombeiros = {},
        inem = {},
        psp = {},
        gnr = {}
    },
    
    -- Response time settings
    response_settings = {
        player_priority_time = 300, -- 5 minutes for players to respond
        npc_backup_delay = 180, -- 3 minutes before NPC backup
        max_distance_km = 5 -- Max distance for player response
    }
}

-- Check for available players in emergency services
function EmergencyResponse.CheckAvailableServices(service_type, emergency_coords)
    local available_players = {}
    
    for playerId, player_data in pairs(EmergencyResponse.active_services[service_type] or {}) do
        local Player = QBCore.Functions.GetPlayer(playerId)
        if Player then
            local player_coords = GetEntityCoords(GetPlayerPed(playerId))
            local distance = #(emergency_coords - player_coords)
            
            -- Check if player is available and within range
            if distance <= (EmergencyResponse.response_settings.max_distance_km * 1000) 
               and player_data.status == "available" then
                table.insert(available_players, {
                    playerId = playerId,
                    distance = distance,
                    response_time = math.ceil(distance / 500 * 60), -- Rough estimate
                    player_data = player_data
                })
            end
        end
    end
    
    -- Sort by distance
    table.sort(available_players, function(a, b) return a.distance < b.distance end)
    
    return available_players
end

-- Smart emergency dispatch system
function EmergencyResponse.DispatchEmergency(emergency_type, coords, description, caller_id)
    local service_type = GetServiceType(emergency_type)
    local available_players = EmergencyResponse.CheckAvailableServices(service_type, coords)
    
    if #available_players > 0 then
        -- Players available - dispatch to them
        return EmergencyResponse.DispatchToPlayers(available_players, emergency_type, coords, description)
    else
        -- No players available - check if any are online but busy
        local online_services = EmergencyResponse.GetOnlineServices(service_type)
        
        if #online_services > 0 then
            -- Players online but busy - send alert and wait
            return EmergencyResponse.AlertBusyPlayers(online_services, emergency_type, coords, description)
        else
            -- No players online - use NPC backup after delay
            return EmergencyResponse.ScheduleNPCResponse(emergency_type, coords, description)
        end
    end
end

function EmergencyResponse.DispatchToPlayers(available_players, emergency_type, coords, description)
    local dispatch_id = "DISP" .. os.time() .. math.random(100, 999)
    
    -- Send dispatch to closest players
    for i, player_info in ipairs(available_players) do
        if i <= 3 then -- Max 3 units dispatched
            local playerId = player_info.playerId
            
            -- Update player status
            EmergencyResponse.active_services[GetServiceType(emergency_type)][playerId].status = "dispatched"
            EmergencyResponse.active_services[GetServiceType(emergency_type)][playerId].current_call = dispatch_id
            
            -- Send dispatch notification
            TriggerClientEvent('pt-emergency:dispatch', playerId, {
                id = dispatch_id,
                type = emergency_type,
                coords = coords,
                description = description,
                priority = GetEmergencyPriority(emergency_type),
                estimated_time = player_info.response_time
            })
            
            -- Notify caller
            if caller_id then
                TriggerClientEvent('QBCore:Notify', caller_id, 
                    string.format("🚨 %s a caminho! Tempo estimado: %d minutos", 
                        GetServiceName(emergency_type), math.ceil(player_info.response_time)), 
                    "info", 8000)
            end
        end
    end
    
    -- Start timeout timer for NPC backup
    CreateThread(function()
        Wait(EmergencyResponse.response_settings.player_priority_time * 1000)
        
        -- Check if players responded
        local responded = EmergencyResponse.CheckPlayerResponse(dispatch_id)
        if not responded then
            -- Players didn't respond - send NPCs
            EmergencyResponse.SendNPCBackup(emergency_type, coords, description)
            
            -- Notify dispatched players that NPCs took over
            for _, player_info in ipairs(available_players) do
                TriggerClientEvent('QBCore:Notify', player_info.playerId, 
                    "⚠️ Não respondeu a tempo - NPCs assumiram a emergência", "warning")
            end
        end
    end)
    
    return {
        success = true,
        dispatch_id = dispatch_id,
        response_type = "players",
        units_dispatched = math.min(3, #available_players)
    }
end

function EmergencyResponse.AlertBusyPlayers(online_services, emergency_type, coords, description)
    -- Alert busy players about the emergency
    for _, playerId in ipairs(online_services) do
        TriggerClientEvent('pt-emergency:alert', playerId, {
            type = emergency_type,
            coords = coords,
            description = description,
            message = "🆘 Emergência aguarda resposta - outros serviços ocupados"
        })
    end
    
    -- Schedule NPC response with delay
    CreateThread(function()
        Wait(EmergencyResponse.response_settings.npc_backup_delay * 1000)
        EmergencyResponse.SendNPCBackup(emergency_type, coords, description)
    end)
    
    return {
        success = true,
        response_type = "delayed_npc",
        message = "Serviços ocupados - NPCs a caminho em 3 minutos"
    }
end

function EmergencyResponse.ScheduleNPCResponse(emergency_type, coords, description)
    -- No players online - immediate NPC response but inform about lack of players
    CreateThread(function()
        Wait(math.random(30, 90) * 1000) -- 30-90 seconds realistic delay
        EmergencyResponse.SendNPCBackup(emergency_type, coords, description)
    end)
    
    return {
        success = true,
        response_type = "npc_only",
        message = "Nenhum " .. GetServiceName(emergency_type) .. " disponível - NPCs a caminho"
    }
end

function EmergencyResponse.SendNPCBackup(emergency_type, coords, description)
    local service_data = GetServiceData(emergency_type)
    
    -- Spawn appropriate emergency vehicles
    for i = 1, service_data.units_to_spawn do
        local vehicle_model = service_data.vehicles[math.random(#service_data.vehicles)]
        local spawn_coords = GetSafeSpawnCoords(coords, i * 50)
        
        -- Spawn emergency vehicle
        local vehicle = CreateVehicle(GetHashKey(vehicle_model), spawn_coords.x, spawn_coords.y, spawn_coords.z, 0.0, true, false)
        
        -- Spawn emergency personnel
        for j = 1, service_data.crew_size do
            local ped_model = service_data.ped_models[math.random(#service_data.ped_models)]
            local ped = CreatePed(4, GetHashKey(ped_model), spawn_coords.x + j, spawn_coords.y + j, spawn_coords.z, 0.0, true, false)
            
            -- Set ped in vehicle
            if j == 1 then
                SetPedIntoVehicle(ped, vehicle, -1) -- Driver
            else
                SetPedIntoVehicle(ped, vehicle, j - 2) -- Passengers
            end
        end
        
        -- Configure emergency vehicle
        SetVehicleEngineOn(vehicle, true, true, false)
        SetVehicleSiren(vehicle, true)
        
        -- Drive to emergency location
        TaskVehicleDriveToCoord(GetPedInVehicle(GetDriverOfVehicle(vehicle)), vehicle, 
                               coords.x, coords.y, coords.z, 25.0, 0, GetHashKey(vehicle_model), 
                               786603, 1.0, true)
    end
    
    -- Notify area about NPC response
    TriggerClientEvent('pt-emergency:npcResponse', -1, {
        type = emergency_type,
        coords = coords,
        message = service_data.arrival_message
    })
end

-- Service registration system
function EmergencyResponse.RegisterServicePlayer(playerId, service_type, rank, badge_number)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    if not EmergencyResponse.active_services[service_type] then
        EmergencyResponse.active_services[service_type] = {}
    end
    
    EmergencyResponse.active_services[service_type][playerId] = {
        citizenid = Player.PlayerData.citizenid,
        name = Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname,
        rank = rank,
        badge_number = badge_number,
        status = "available", -- available, busy, dispatched, off_duty
        login_time = os.time(),
        calls_responded = 0,
        current_call = nil
    }
    
    TriggerClientEvent('QBCore:Notify', playerId, 
        string.format("🚨 Registado como %s - Estado: Disponível", GetServiceName(service_type)), "success")
    
    return true
end

function EmergencyResponse.UpdatePlayerStatus(playerId, service_type, new_status)
    if EmergencyResponse.active_services[service_type] and 
       EmergencyResponse.active_services[service_type][playerId] then
        EmergencyResponse.active_services[service_type][playerId].status = new_status
        
        TriggerClientEvent('QBCore:Notify', playerId, 
            string.format("📊 Estado alterado para: %s", new_status), "info")
        
        return true
    end
    return false
end

-- Utility functions
function GetServiceType(emergency_type)
    local service_map = {
        fire = "bombeiros",
        medical = "inem",
        police = "psp",
        highway = "gnr"
    }
    return service_map[emergency_type] or "psp"
end

function GetServiceName(emergency_type)
    local names = {
        fire = "Bombeiros",
        medical = "INEM",
        police = "PSP",
        highway = "GNR"
    }
    return names[emergency_type] or "Forças de Segurança"
end

function GetServiceData(emergency_type)
    local data = {
        fire = {
            units_to_spawn = 2,
            vehicles = {"firetruk", "ambulance"},
            ped_models = {"s_m_y_fireman_01", "s_m_m_paramedic_01"},
            crew_size = 2,
            arrival_message = "🚒 Bombeiros chegaram ao local"
        },
        medical = {
            units_to_spawn = 1,
            vehicles = {"ambulance"},
            ped_models = {"s_m_m_paramedic_01"},
            crew_size = 2,
            arrival_message = "🚑 INEM chegou ao local"
        },
        police = {
            units_to_spawn = 2,
            vehicles = {"police", "police2"},
            ped_models = {"s_m_y_cop_01"},
            crew_size = 2,
            arrival_message = "🚔 PSP chegou ao local"
        }
    }
    return data[emergency_type] or data.police
end

-- Export functions
exports('DispatchEmergency', EmergencyResponse.DispatchEmergency)
exports('RegisterServicePlayer', EmergencyResponse.RegisterServicePlayer)
exports('UpdatePlayerStatus', EmergencyResponse.UpdatePlayerStatus)

-- Register events
RegisterNetEvent('pt-emergency:call112', function(emergency_type, coords, description)
    local src = source
    EmergencyResponse.DispatchEmergency(emergency_type, coords, description, src)
end)

RegisterNetEvent('pt-emergency:registerService', function(service_type, rank, badge_number)
    local src = source
    EmergencyResponse.RegisterServicePlayer(src, service_type, rank, badge_number)
end)

RegisterNetEvent('pt-emergency:updateStatus', function(service_type, new_status)
    local src = source
    EmergencyResponse.UpdatePlayerStatus(src, service_type, new_status)
end)

-- Initialize system
CreateThread(function()
    print("🚨 Sistema Inteligente de Emergências carregado!")
    print("✅ Prioriza jogadores sobre NPCs")
    print("✅ Backup automático de NPCs")
    print("✅ Sistema de dispatch realista")
end)
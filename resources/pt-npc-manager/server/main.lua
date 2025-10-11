-- 🇵🇹 Intelligent NPC Density Management System
-- Balances NPCs based on server population and performance

local QBCore = exports['qb-core']:GetCoreObject()

local NPCManager = {
    -- Dynamic density settings
    density_settings = {
        max_npcs_per_player = 3, -- Maximum 3 NPCs per online player
        min_npcs_total = 10, -- Minimum NPCs even with 1 player
        max_npcs_total = 100, -- Absolute maximum
        performance_threshold = 0.8, -- Reduce NPCs if server performance drops below 80%
    },
    
    -- NPC zones with priorities
    zones = {
        {
            name = "Centro Lisboa",
            coords = {x = -269.4, y = -957.3, z = 31.2},
            radius = 500,
            priority = "high", -- Always has NPCs
            max_npcs = 15,
            npc_types = {"business", "tourist", "local"}
        },
        {
            name = "Centro Porto",
            coords = {x = -1037.5, y = -2737.6, z = 20.2},
            radius = 400,
            priority = "high",
            max_npcs = 12,
            npc_types = {"business", "local", "student"}
        },
        {
            name = "Universidade",
            coords = {x = 373.8, y = 325.6, z = 103.6},
            radius = 300,
            priority = "medium",
            max_npcs = 8,
            npc_types = {"student", "professor", "staff"},
            active_hours = {8, 18} -- Only active during day
        },
        {
            name = "Hospital",
            coords = {x = 295.8, y = -584.2, z = 43.3},
            radius = 200,
            priority = "high",
            max_npcs = 6,
            npc_types = {"medical", "patient", "visitor"}
        },
        {
            name = "Aeroporto",
            coords = {x = -1037.5, y = -2893.6, z = 13.9},
            radius = 600,
            priority = "medium",
            max_npcs = 10,
            npc_types = {"traveler", "staff", "security"}
        },
        {
            name = "Zona Residencial",
            coords = {x = -1424.2, y = -270.0, z = 46.2},
            radius = 800,
            priority = "low",
            max_npcs = 5,
            npc_types = {"resident", "local"},
            active_hours = {7, 22} -- Residential quiet hours
        }
    },
    
    -- Active NPCs tracking
    active_npcs = {},
    performance_monitor = {
        last_check = 0,
        cpu_usage = 0,
        memory_usage = 0
    }
}

-- Calculate optimal NPC count based on server conditions
function NPCManager.CalculateOptimalNPCCount()
    local online_players = #GetPlayers()
    local base_npcs = math.min(
        NPCManager.density_settings.max_npcs_per_player * online_players,
        NPCManager.density_settings.max_npcs_total
    )
    
    -- Ensure minimum NPCs
    base_npcs = math.max(base_npcs, NPCManager.density_settings.min_npcs_total)
    
    -- Performance-based reduction
    local performance_factor = NPCManager.GetServerPerformance()
    if performance_factor < NPCManager.density_settings.performance_threshold then
        base_npcs = math.floor(base_npcs * performance_factor)
    end
    
    return base_npcs
end

-- Intelligent NPC spawning based on player proximity and zones
function NPCManager.UpdateNPCDensity()
    local optimal_count = NPCManager.CalculateOptimalNPCCount()
    local current_count = #NPCManager.active_npcs
    local players = GetPlayers()
    
    if current_count > optimal_count then
        -- Too many NPCs - remove some smartly
        NPCManager.RemoveExcessNPCs(current_count - optimal_count, players)
    elseif current_count < optimal_count then
        -- Need more NPCs - spawn near players
        NPCManager.SpawnNearPlayers(optimal_count - current_count, players)
    end
    
    -- Update existing NPCs behavior
    NPCManager.UpdateNPCBehavior(players)
end

function NPCManager.SpawnNearPlayers(npcs_to_spawn, players)
    local spawned = 0
    
    for _, playerId in ipairs(players) do
        if spawned >= npcs_to_spawn then break end
        
        local player_ped = GetPlayerPed(playerId)
        local player_coords = GetEntityCoords(player_ped)
        
        -- Find appropriate zone for player
        local zone = NPCManager.FindNearestZone(player_coords)
        if zone then
            local zone_npc_count = NPCManager.CountNPCsInZone(zone)
            if zone_npc_count < zone.max_npcs then
                -- Spawn NPC in this zone
                local spawn_coords = NPCManager.GetSafeSpawnCoordsInZone(zone, player_coords)
                if spawn_coords then
                    NPCManager.SpawnIntelligentNPC(spawn_coords, zone, playerId)
                    spawned = spawned + 1
                end
            end
        end
    end
end

function NPCManager.RemoveExcessNPCs(npcs_to_remove, players)
    -- Remove NPCs that are furthest from players and in low-priority zones
    local npc_distances = {}
    
    for npc_id, npc_data in pairs(NPCManager.active_npcs) do
        if DoesEntityExist(npc_data.entity) then
            local npc_coords = GetEntityCoords(npc_data.entity)
            local min_distance = math.huge
            
            -- Find distance to nearest player
            for _, playerId in ipairs(players) do
                local player_coords = GetEntityCoords(GetPlayerPed(playerId))
                local distance = #(npc_coords - player_coords)
                min_distance = math.min(min_distance, distance)
            end
            
            table.insert(npc_distances, {
                npc_id = npc_id,
                distance = min_distance,
                priority = npc_data.zone.priority
            })
        else
            -- Remove invalid NPCs
            NPCManager.active_npcs[npc_id] = nil
        end
    end
    
    -- Sort by priority (low first) and distance (far first)
    table.sort(npc_distances, function(a, b)
        if a.priority ~= b.priority then
            local priority_values = {low = 1, medium = 2, high = 3}
            return priority_values[a.priority] < priority_values[b.priority]
        end
        return a.distance > b.distance
    end)
    
    -- Remove excess NPCs
    for i = 1, math.min(npcs_to_remove, #npc_distances) do
        local npc_to_remove = npc_distances[i]
        NPCManager.RemoveNPC(npc_to_remove.npc_id)
    end
end

function NPCManager.SpawnIntelligentNPC(coords, zone, near_player_id)
    -- Choose appropriate NPC type for zone
    local npc_type = zone.npc_types[math.random(#zone.npc_types)]
    local npc_config = NPCManager.GetNPCConfig(npc_type)
    
    -- Spawn NPC
    local model = GetHashKey(npc_config.model)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(1)
    end
    
    local npc = CreatePed(4, model, coords.x, coords.y, coords.z, math.random(0, 360), false, true)
    
    -- Configure NPC
    SetEntityAsMissionEntity(npc, true, true)
    SetPedCanPlayGestureAnims(npc, true)
    SetPedCanPlayAmbientAnims(npc, true)
    
    -- Create NPC data
    local npc_id = NetworkGetNetworkIdFromEntity(npc)
    NPCManager.active_npcs[npc_id] = {
        entity = npc,
        type = npc_type,
        zone = zone,
        spawn_time = GetGameTimer(),
        last_interaction = 0,
        player_interactions = {},
        behavior_state = "idle"
    }
    
    -- Start NPC behavior
    NPCManager.StartNPCBehavior(npc_id, near_player_id)
    
    return npc
end

function NPCManager.GetNPCConfig(npc_type)
    local configs = {
        business = {
            model = "a_m_m_business_01",
            walking_speed = 1.0,
            conversation_chance = 0.7,
            activities = {"walking", "phone_call", "waiting"}
        },
        tourist = {
            model = "a_f_y_tourist_01",
            walking_speed = 0.8,
            conversation_chance = 0.9,
            activities = {"sightseeing", "photo_taking", "map_reading"}
        },
        local = {
            model = "a_m_m_portugoose_01",
            walking_speed = 1.1,
            conversation_chance = 0.8,
            activities = {"coffee_drinking", "newspaper_reading", "chatting"}
        },
        student = {
            model = "a_m_y_stud_02",
            walking_speed = 1.2,
            conversation_chance = 0.6,
            activities = {"studying", "group_discussion", "rushing"}
        },
        medical = {
            model = "s_m_m_doctor_01",
            walking_speed = 1.0,
            conversation_chance = 0.4,
            activities = {"medical_work", "clipboard_checking", "patient_care"}
        }
    }
    return configs[npc_type] or configs.local
end

-- Performance monitoring
function NPCManager.GetServerPerformance()
    -- Simple performance estimation based on NPCs and players
    local current_time = GetGameTimer()
    if current_time - NPCManager.performance_monitor.last_check < 30000 then
        return NPCManager.performance_monitor.cpu_usage
    end
    
    NPCManager.performance_monitor.last_check = current_time
    
    local total_entities = #NPCManager.active_npcs + #GetPlayers()
    local performance_factor = math.max(0.3, 1.0 - (total_entities / 200))
    
    NPCManager.performance_monitor.cpu_usage = performance_factor
    return performance_factor
end

-- Smart NPC behavior
function NPCManager.StartNPCBehavior(npc_id, near_player_id)
    CreateThread(function()
        while NPCManager.active_npcs[npc_id] and DoesEntityExist(NPCManager.active_npcs[npc_id].entity) do
            local npc_data = NPCManager.active_npcs[npc_id]
            local npc = npc_data.entity
            
            -- Check if any players are nearby
            local players_nearby = NPCManager.GetPlayersNearNPC(npc_data, 50.0)
            
            if #players_nearby > 0 then
                -- Players nearby - be more active
                NPCManager.PerformActiveGehavior(npc_data, players_nearby)
                Wait(math.random(5000, 10000)) -- 5-10 seconds
            else
                -- No players nearby - reduce activity
                NPCManager.PerformIdleBehavior(npc_data)
                Wait(math.random(15000, 30000)) -- 15-30 seconds
            end
        end
    end)
end

function NPCManager.GetPlayersNearNPC(npc_data, max_distance)
    local npc_coords = GetEntityCoords(npc_data.entity)
    local nearby_players = {}
    
    for _, playerId in ipairs(GetPlayers()) do
        local player_coords = GetEntityCoords(GetPlayerPed(playerId))
        local distance = #(npc_coords - player_coords)
        
        if distance <= max_distance then
            table.insert(nearby_players, {
                playerId = playerId,
                distance = distance
            })
        end
    end
    
    return nearby_players
end

-- Zone utilities
function NPCManager.FindNearestZone(coords)
    local nearest_zone = nil
    local nearest_distance = math.huge
    
    for _, zone in ipairs(NPCManager.zones) do
        local distance = #(coords - vector3(zone.coords.x, zone.coords.y, zone.coords.z))
        if distance <= zone.radius and distance < nearest_distance then
            -- Check if zone is active (time-based)
            if NPCManager.IsZoneActive(zone) then
                nearest_zone = zone
                nearest_distance = distance
            end
        end
    end
    
    return nearest_zone
end

function NPCManager.IsZoneActive(zone)
    if not zone.active_hours then return true end
    
    local current_hour = GetClockHours()
    return current_hour >= zone.active_hours[1] and current_hour <= zone.active_hours[2]
end

-- Export functions
exports('UpdateNPCDensity', NPCManager.UpdateNPCDensity)
exports('GetActiveNPCCount', function() return #NPCManager.active_npcs end)
exports('GetServerPerformance', NPCManager.GetServerPerformance)

-- Initialize system
CreateThread(function()
    print("🤖 Sistema Inteligente de NPCs carregado!")
    print("✅ Densidade dinâmica baseada em jogadores")
    print("✅ Monitorização de performance")
    print("✅ Zonas prioritárias")
    
    -- Update NPC density every 30 seconds
    while true do
        Wait(30000)
        NPCManager.UpdateNPCDensity()
    end
end)
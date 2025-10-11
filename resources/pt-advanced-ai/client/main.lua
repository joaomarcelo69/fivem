-- 🇵🇹 Advanced AI Portuguese NPCs
-- Realistic AI behavior with Portuguese cultural context

local QBCore = exports['qb-core']:GetCoreObject()

-- Advanced AI Configuration
local AIConfig = {
    -- Portuguese personality traits
    personalities = {
        {
            name = "Lisboeta Tradicional",
            traits = {"friendly", "talkative", "proud", "helpful"},
            phrases = {
                greeting = {"Bom dia!", "Olá, como está?", "Tudo bem por aí?"},
                goodbye = {"Até logo!", "Fique bem!", "Um bom dia!"},
                help = {"Posso ajudar?", "Em que posso ser útil?", "Diga lá!"}
            },
            behavior = {
                walking_speed = 1.0,
                reaction_time = 2.0,
                conversation_chance = 0.8
            }
        },
        {
            name = "Portuense Trabalhador",
            traits = {"hardworking", "direct", "honest", "loyal"},
            phrases = {
                greeting = {"Olá!", "Bom dia, amigo!", "Como vai isso?"},
                goodbye = {"Tchau!", "Até à próxima!", "Boa sorte!"},
                work = {"O trabalho chama!", "Vamos lá trabalhar!", "Não há tempo a perder!"}
            },
            behavior = {
                walking_speed = 1.2,
                reaction_time = 1.5,
                work_focus = 0.9
            }
        },
        {
            name = "Alentejano Calmo",
            traits = {"calm", "wise", "patient", "philosophical"},
            phrases = {
                greeting = {"Olá, meu caro!", "Bom dia, amigo!", "Como tem passado?"},
                goodbye = {"Vá com Deus!", "Até qualquer dia!", "Que corra tudo bem!"},
                wisdom = {"Devagar se vai ao longe", "Com calma...", "A pressa é inimiga da perfeição"}
            },
            behavior = {
                walking_speed = 0.8,
                reaction_time = 3.0,
                philosophy_chance = 0.6
            }
        }
    },
    
    -- Realistic Portuguese activities
    activities = {
        {
            name = "café_conversa",
            locations = {"café", "pastelaria", "bar"},
            duration = {min = 300, max = 900}, -- 5-15 minutes
            props = {"prop_coffee_cup", "prop_newspaper"},
            animations = {"amb@world_human_drinking@coffee@male@idle_a"}
        },
        {
            name = "compras_mercado",
            locations = {"mercado", "supermercado", "loja"},
            duration = {min = 180, max = 600},
            props = {"prop_shopping_bags01", "prop_food_bs_bag_01"},
            animations = {"amb@world_human_shopping_bag@male@idle_a"}
        },
        {
            name = "conversa_vizinhos",
            locations = {"rua", "praça", "jardim"},
            duration = {min = 120, max = 480},
            group_activity = true,
            animations = {"amb@world_human_hang_out_street@female_arms_crossed@idle_a"}
        }
    },
    
    -- Portuguese cultural events
    events = {
        {
            name = "Santos Populares",
            month = 6,
            duration_days = 30,
            activities = {"arraial", "sardinhada", "marchas"},
            decorations = {"balloons", "flags", "lights"}
        },
        {
            name = "Festa da Francesinha",
            location = "Porto",
            frequency = "weekly",
            special_items = {"francesinha", "cerveja", "vinho_verde"}
        },
        {
            name = "Feira do Livro",
            duration_days = 15,
            activities = {"leitura", "compra_livros", "autografos"},
            cultural_boost = 1.5
        }
    }
}

-- Advanced AI Brain System
local AIBrain = {}
AIBrain.__index = AIBrain

function AIBrain:new(npcData)
    local instance = {
        npc = npcData,
        personality = AIConfig.personalities[math.random(#AIConfig.personalities)],
        mood = 100, -- 0-100 happiness scale
        energy = 100, -- 0-100 energy scale
        social_need = math.random(30, 80),
        current_activity = nil,
        memory = {}, -- Stores interactions with players
        schedule = {}, -- Daily schedule
        relationships = {} -- Relationships with other NPCs
    }
    setmetatable(instance, AIBrain)
    return instance
end

function AIBrain:think()
    -- Advanced decision making based on multiple factors
    local decision_factors = {
        mood = self.mood / 100,
        energy = self.energy / 100,
        social_need = self.social_need / 100,
        time_of_day = GetClockHours() / 24,
        weather = GetWeatherTypeTransition()
    }
    
    -- Calculate best activity
    local best_activity = self:calculateBestActivity(decision_factors)
    
    if best_activity then
        self:startActivity(best_activity)
    end
end

function AIBrain:calculateBestActivity(factors)
    local scored_activities = {}
    
    for _, activity in ipairs(AIConfig.activities) do
        local score = 0
        
        -- Time-based scoring
        if activity.name == "café_conversa" and factors.time_of_day > 0.3 and factors.time_of_day < 0.6 then
            score = score + 30
        elseif activity.name == "compras_mercado" and factors.time_of_day > 0.4 and factors.time_of_day < 0.8 then
            score = score + 25
        end
        
        -- Mood-based scoring
        if factors.mood > 0.7 and activity.group_activity then
            score = score + 20
        elseif factors.mood < 0.4 and not activity.group_activity then
            score = score + 15
        end
        
        -- Energy-based scoring
        if factors.energy > 0.6 then
            score = score + 10
        end
        
        -- Social need scoring
        if factors.social_need > 0.6 and activity.group_activity then
            score = score + 25
        end
        
        table.insert(scored_activities, {activity = activity, score = score})
    end
    
    -- Sort by score and return best
    table.sort(scored_activities, function(a, b) return a.score > b.score end)
    return scored_activities[1] and scored_activities[1].activity or nil
end

function AIBrain:interactWithPlayer(playerId)
    local player = QBCore.Functions.GetPlayer(playerId)
    if not player then return end
    
    -- Generate contextual response based on personality and situation
    local response = self:generateResponse(player)
    
    -- Store interaction in memory
    if not self.memory[playerId] then
        self.memory[playerId] = {
            interactions = 0,
            last_interaction = 0,
            relationship_level = 0
        }
    end
    
    self.memory[playerId].interactions = self.memory[playerId].interactions + 1
    self.memory[playerId].last_interaction = GetGameTimer()
    
    -- Relationship building
    self:updateRelationship(playerId)
    
    return response
end

function AIBrain:generateResponse(player)
    local responses = self.personality.phrases
    local current_time = GetClockHours()
    
    -- Time-based greetings
    if current_time >= 6 and current_time < 12 then
        return responses.greeting[math.random(#responses.greeting)]
    elseif current_time >= 12 and current_time < 20 then
        return "Boa tarde! " .. (responses.help and responses.help[math.random(#responses.help)] or "")
    else
        return "Boa noite! " .. (responses.goodbye and responses.goodbye[math.random(#responses.goodbye)] or "")
    end
end

-- Advanced NPC Management System
local NPCManager = {}
local active_npcs = {}

function NPCManager.SpawnIntelligentNPC(coords, personality_type)
    local model = GetHashKey("a_m_m_business_01")
    
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(1)
    end
    
    local npc = CreatePed(4, model, coords.x, coords.y, coords.z, coords.w or 0.0, false, true)
    
    -- Advanced NPC setup
    SetEntityAsMissionEntity(npc, true, true)
    SetPedCanPlayGestureAnims(npc, true)
    SetPedCanPlayAmbientAnims(npc, true)
    SetPedCanPlayAmbientBaseAnims(npc, true)
    
    -- Create AI brain
    local npcData = {
        entity = npc,
        id = NetworkGetNetworkIdFromEntity(npc),
        coords = coords,
        personality_type = personality_type or 1
    }
    
    local brain = AIBrain:new(npcData)
    active_npcs[npc] = brain
    
    -- Start AI thinking process
    CreateThread(function()
        while DoesEntityExist(npc) do
            brain:think()
            
            -- Update mood and energy based on environment
            NPCManager.UpdateNPCStats(brain)
            
            Wait(math.random(5000, 15000)) -- Think every 5-15 seconds
        end
    end)
    
    return npc, brain
end

function NPCManager.UpdateNPCStats(brain)
    local weather = GetWeatherTypeTransition()
    local hour = GetClockHours()
    
    -- Weather affects mood
    if weather == GetHashKey("SUNNY") or weather == GetHashKey("CLEAR") then
        brain.mood = math.min(100, brain.mood + 0.5)
    elseif weather == GetHashKey("RAIN") or weather == GetHashKey("THUNDER") then
        brain.mood = math.max(0, brain.mood - 0.3)
    end
    
    -- Time affects energy
    if hour >= 22 or hour <= 6 then
        brain.energy = math.max(0, brain.energy - 1.0)
    elseif hour >= 7 and hour <= 9 then
        brain.energy = math.min(100, brain.energy + 2.0)
    end
    
    -- Social need increases over time
    brain.social_need = math.min(100, brain.social_need + 0.1)
end

-- Portuguese Cultural Events System
local CulturalEvents = {}

function CulturalEvents.StartSantosPopulares()
    print("🇵🇹 Iniciando Santos Populares!")
    
    -- Spawn special NPCs for the event
    local event_locations = {
        {x = -269.4, y = -957.3, z = 31.2, w = 205.8}, -- Alfama
        {x = -1037.5, y = -2737.6, z = 20.2, w = 150.1}, -- Los Santos Beach
        {x = 373.8, y = 325.6, z = 103.6, w = 165.2} -- Vinewood
    }
    
    for _, location in ipairs(event_locations) do
        local npc, brain = NPCManager.SpawnIntelligentNPC(location, 1)
        
        -- Give special event behavior
        brain.current_activity = "santos_populares"
        brain.mood = 100
        
        -- Add special props
        CreateThread(function()
            local sardine_prop = CreateObject(GetHashKey("prop_food_bs_burg2"), location.x + 1, location.y, location.z, true, true, true)
            local balloon_prop = CreateObject(GetHashKey("prop_balloon_01"), location.x - 1, location.y, location.z + 2, true, true, true)
        end)
    end
    
    -- Notify all players
    TriggerClientEvent('QBCore:Notify', -1, "🎉 Santos Populares começaram! Vão às festas populares!", "success", 10000)
end

-- Advanced Portuguese Language System
local LanguageSystem = {}

LanguageSystem.portuguese_expressions = {
    surprise = {"Credo!", "Olha só!", "Não acredito!", "Caramba!", "Nossa Senhora!"},
    agreement = {"Pois é!", "Exatamente!", "Tem razão!", "Claro que sim!", "Sem dúvida!"},
    disagreement = {"Não concordo!", "Isso não está certo!", "Acho que não!", "Tenho dúvidas!"},
    frustration = {"Que chatice!", "Isto não pode ser!", "Que aborrecimento!", "Que seca!"},
    happiness = {"Que bom!", "Estou nas nuvens!", "Que alegria!", "Fantástico!"},
    regional = {
        norte = {"Pronto!", "Olha lá!", "Ena pá!", "Deixa lá ver!"},
        centro = {"Ora vejam!", "Pois sim!", "Está certo!", "Muito bem!"},
        sul = {"Olha aí!", "Pronto pronto!", "Que se há de fazer!", "Assim é!"}
    }
}

function LanguageSystem.GetContextualExpression(emotion, region)
    region = region or "norte"
    
    local expressions = LanguageSystem.portuguese_expressions[emotion]
    if expressions then
        return expressions[math.random(#expressions)]
    end
    
    -- Fallback to regional expressions
    local regional = LanguageSystem.portuguese_expressions.regional[region]
    return regional[math.random(#regional)]
end

-- Export functions for other resources
exports('SpawnIntelligentNPC', NPCManager.SpawnIntelligentNPC)
exports('StartCulturalEvent', CulturalEvents.StartSantosPopulares)
exports('GetPortugueseExpression', LanguageSystem.GetContextualExpression)

-- Initialize system
CreateThread(function()
    print("🇵🇹 Sistema de IA Avançado Português carregado!")
    print("✅ NPCs inteligentes com personalidade portuguesa")
    print("✅ Sistema de eventos culturais")
    print("✅ Expressões regionais portuguesas")
    
    -- Auto-spawn some intelligent NPCs in key locations
    Wait(5000)
    
    local spawn_locations = {
        {x = -269.4, y = -957.3, z = 31.2, w = 205.8, type = 1}, -- Alfama style
        {x = -1037.5, y = -2737.6, z = 20.2, w = 150.1, type = 2}, -- Porto style
        {x = 373.8, y = 325.6, z = 103.6, w = 165.2, type = 3} -- Alentejo style
    }
    
    for _, location in ipairs(spawn_locations) do
        NPCManager.SpawnIntelligentNPC(location, location.type)
        Wait(2000)
    end
end)
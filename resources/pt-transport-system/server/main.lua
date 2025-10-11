-- 🇵🇹 Advanced Portuguese Public Transport System
-- Metro, Comboios, Autocarros with real schedules and routes

local QBCore = exports['qb-core']:GetCoreObject()

-- Real Portuguese transport systems
local TransportSystem = {
    -- Metro de Lisboa real stations
    metro_lisboa = {
        linhas = {
            azul = {
                name = "Linha Azul",
                stations = {
                    "Reboleira", "Amadora Este", "Alfornelos", "Pontinha", 
                    "Carnide", "Colégio Militar/Luz", "Alto dos Moinhos", 
                    "Laranjeiras", "Jardim Zoológico", "Praça de Espanha", 
                    "São Sebastião", "Parque", "Marquês de Pombal", 
                    "Avenida", "Rossio", "Terreiro do Paço", "Santa Apolónia"
                },
                color = {r = 0, g = 100, b = 200}
            },
            amarela = {
                name = "Linha Amarela",
                stations = {
                    "Odivelas", "Senhor Roubado", "Ameixoeira", "Lumiar", 
                    "Quinta das Conchas", "Campo Grande", "Cidade Universitária", 
                    "Entre Campos", "Campo Pequeno", "Saldanha", "Picoas", 
                    "Marquês de Pombal", "Rato", "Cais do Sodré"
                },
                color = {r = 255, g = 255, b = 0}
            },
            verde = {
                name = "Linha Verde",
                stations = {
                    "Telheiras", "Campo Grande", "Alvalade", "Roma", 
                    "Areeiro", "Alameda", "Arroios", "Anjos", "Intendente", 
                    "Martim Moniz", "Rossio", "Baixa-Chiado", "Cais do Sodré"
                },
                color = {r = 0, g = 150, b = 0}
            },
            vermelha = {
                name = "Linha Vermelha",
                stations = {
                    "Aeroporto", "Encarnação", "Moscavide", "Oriente", 
                    "Cabo Ruivo", "Olivais", "Chelas", "Bela Vista", 
                    "Olaias", "Alameda", "Saldanha", "São Sebastião"
                },
                color = {r = 200, b = 0, g = 0}
            }
        },
        precos = {
            bilhete_unitario = 1.50,
            caderneta_10_viagens = 14.50,
            passe_mensal = 40.00,
            passe_navegante = 30.00
        }
    },
    
    -- Metro do Porto real stations
    metro_porto = {
        linhas = {
            a = {
                name = "Linha A (Azul) - Estádio do Dragão/Campanhã ↔ Senhor de Matosinhos",
                stations = {
                    "Estádio do Dragão", "Dragão", "Campanhã", "Heroísmo", 
                    "Jardim do Morro", "General Torres", "Câmara de Gaia", 
                    "Jardim do Morro", "São Bento", "Trindade", "Bolhão", 
                    "Campo 24 de Agosto", "Matosinhos Sul", "Senhor de Matosinhos"
                },
                color = {r = 0, g = 100, b = 200}
            },
            b = {
                name = "Linha B (Vermelha) - Estádio do Dragão ↔ Póvoa de Varzim",
                stations = {
                    "Estádio do Dragão", "Contumil", "Nasoni", "Aeroporto", 
                    "Custoias", "Vairão", "Pedras Rubras", "Mindelo", 
                    "Modivas", "Vila do Conde", "Azurara", "Póvoa de Varzim"
                },
                color = {r = 200, g = 0, b = 0}
            }
        },
        precos = {
            bilhete_unitario = 1.20,
            passe_mensal = 30.00
        }
    },
    
    -- CP - Comboios de Portugal routes
    comboios = {
        intercidades = {
            routes = {
                {
                    name = "Lisboa - Porto",
                    stations = {"Lisboa Santa Apolónia", "Santarém", "Coimbra-B", "Aveiro", "Porto-Campanhã"},
                    duration = 150, -- minutes
                    price = 25.00
                },
                {
                    name = "Lisboa - Faro",
                    stations = {"Lisboa Oriente", "Pinhal Novo", "Beja", "Faro"},
                    duration = 180,
                    price = 22.00
                },
                {
                    name = "Porto - Braga",
                    stations = {"Porto-São Bento", "Nine", "Braga"},
                    duration = 60,
                    price = 3.50
                }
            }
        },
        urbanos = {
            lisboa = {
                linhas = {
                    sintra = {"Lisboa-Rossio", "Agualva-Cacém", "Sintra"},
                    cascais = {"Lisboa-Cais do Sodré", "Belém", "Oeiras", "Cascais"}
                }
            },
            porto = {
                linhas = {
                    aveiro = {"Porto-São Bento", "Gaia", "Espinho", "Aveiro"},
                    guimaraes = {"Porto-Campanhã", "Ermesinde", "Guimarães"}
                }
            }
        }
    },
    
    -- Bus systems (Carris Lisboa, STCP Porto)
    autocarros = {
        carris_lisboa = {
            linhas = {
                "28E", "15E", "25E", "18E", "37", "44", "83", "201", "207", "208"
            },
            precos = {
                bilhete_bordo = 2.00,
                bilhete_zapping = 1.34
            }
        },
        stcp_porto = {
            linhas = {
                "1M", "3M", "6M", "35", "37", "78", "200", "201", "207"
            },
            precos = {
                bilhete_unitario = 1.20,
                passe_mensal = 30.00
            }
        }
    }
}

-- Real-time transport tracking
local ActiveTransports = {}
local TransportSchedules = {}

-- Initialize transport schedules
function InitializeSchedules()
    -- Metro Lisboa schedule (6:30 - 1:00)
    for linha, data in pairs(TransportSystem.metro_lisboa.linhas) do
        TransportSchedules[linha] = {}
        
        -- Generate realistic schedule every 3-6 minutes
        local current_time = 6.5 * 60 -- 6:30 AM in minutes
        local end_time = 25 * 60 -- 1:00 AM next day
        
        while current_time < end_time do
            for i, station in ipairs(data.stations) do
                table.insert(TransportSchedules[linha], {
                    station = station,
                    time = current_time + (i * 2), -- 2 minutes between stations
                    direction = "forward"
                })
            end
            
            current_time = current_time + math.random(3, 6)
        end
    end
    
    print("🚇 Horários de transporte público inicializados!")
end

-- Advanced ticket system
local TicketSystem = {}

function TicketSystem.CreateNavegante(playerId, zone)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    local navegante_zones = {
        ["1"] = {price = 30.00, name = "Lisboa (Zona 1)"},
        ["2"] = {price = 37.00, name = "Lisboa + Sintra/Cascais (Zona 2)"},
        ["3"] = {price = 55.00, name = "Grande Lisboa (Zona 3)"}
    }
    
    local selected_zone = navegante_zones[tostring(zone)] or navegante_zones["1"]
    
    local ticket = {
        type = "navegante",
        zone = zone,
        zone_name = selected_zone.name,
        price = selected_zone.price,
        valid_until = os.time() + (30 * 24 * 60 * 60), -- 30 days
        trips_used = 0,
        created_date = os.time()
    }
    
    -- Charge player
    if Player.Functions.RemoveMoney('bank', selected_zone.price) then
        -- Save ticket to database
        MySQL.insert('INSERT INTO pt_transport_tickets (citizenid, ticket_type, ticket_data) VALUES (?, ?, ?)', {
            Player.PlayerData.citizenid,
            'navegante',
            json.encode(ticket)
        })
        
        TriggerClientEvent('QBCore:Notify', playerId, 
            string.format("🎫 Passe Navegante criado! Zona: %s | €%.2f", selected_zone.name, selected_zone.price), 
            "success")
        
        return ticket
    else
        TriggerClientEvent('QBCore:Notify', playerId, "❌ Dinheiro insuficiente!", "error")
        return false
    end
end

function TicketSystem.ValidateTicket(playerId, transport_type)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    local result = MySQL.query.await('SELECT * FROM pt_transport_tickets WHERE citizenid = ? AND ticket_type = ? ORDER BY created_date DESC LIMIT 1', {
        Player.PlayerData.citizenid,
        'navegante'
    })
    
    if result[1] then
        local ticket_data = json.decode(result[1].ticket_data)
        
        if os.time() <= ticket_data.valid_until then
            -- Ticket is valid
            ticket_data.trips_used = ticket_data.trips_used + 1
            
            -- Update database
            MySQL.update('UPDATE pt_transport_tickets SET ticket_data = ? WHERE id = ?', {
                json.encode(ticket_data),
                result[1].id
            })
            
            return true
        else
            TriggerClientEvent('QBCore:Notify', playerId, "🎫 Passe expirado! Compre um novo.", "error")
            return false
        end
    else
        TriggerClientEvent('QBCore:Notify', playerId, "❌ Sem bilhete válido! Compre um passe.", "error")
        return false
    end
end

-- Transport simulation system
local TransportSimulation = {}

function TransportSimulation.SpawnMetroTrain(linha, direction)
    local linha_data = TransportSystem.metro_lisboa.linhas[linha]
    if not linha_data then return end
    
    -- Spawn metro train model
    local model = GetHashKey("metrotrain") -- Custom metro model
    local spawn_coords = GetRandomStationCoords(linha)
    
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(1)
    end
    
    local train = CreateVehicle(model, spawn_coords.x, spawn_coords.y, spawn_coords.z, 0.0, true, false)
    
    -- Configure train
    SetEntityAsMissionEntity(train, true, true)
    SetVehicleDoorsLocked(train, 1) -- Unlocked
    SetVehicleEngineOn(train, true, true, false)
    
    -- Create train data
    local train_data = {
        entity = train,
        linha = linha,
        direction = direction,
        current_station = 1,
        next_station_time = GetGameTimer() + 120000, -- 2 minutes
        passengers = {}
    }
    
    ActiveTransports[train] = train_data
    
    -- Start train movement thread
    CreateThread(function()
        TransportSimulation.MoveTrainAlongRoute(train, train_data)
    end)
    
    return train
end

function TransportSimulation.MoveTrainAlongRoute(train, train_data)
    local stations = TransportSystem.metro_lisboa.linhas[train_data.linha].stations
    
    while DoesEntityExist(train) do
        local current_time = GetGameTimer()
        
        if current_time >= train_data.next_station_time then
            -- Arrive at next station
            train_data.current_station = train_data.current_station + 1
            
            if train_data.current_station > #stations then
                -- End of line, reverse direction
                train_data.current_station = 1
                train_data.direction = train_data.direction == "forward" and "backward" or "forward"
            end
            
            local station_name = stations[train_data.current_station]
            
            -- Notify passengers
            for passenger_id, _ in pairs(train_data.passengers) do
                TriggerClientEvent('QBCore:Notify', passenger_id, 
                    string.format("🚇 Chegada à estação: %s", station_name), "info")
            end
            
            -- Set next station time (2-3 minutes)
            train_data.next_station_time = current_time + math.random(120000, 180000)
        end
        
        Wait(5000) -- Check every 5 seconds
    end
end

-- Real-time transport API
function GetRealTimeArrivals(station_name, transport_type)
    local arrivals = {}
    
    if transport_type == "metro_lisboa" then
        for linha, data in pairs(TransportSystem.metro_lisboa.linhas) do
            for i, station in ipairs(data.stations) do
                if station == station_name then
                    -- Calculate next arrival based on schedule
                    local next_arrival = math.random(1, 8) -- 1-8 minutes
                    table.insert(arrivals, {
                        linha = data.name,
                        destination = data.stations[#data.stations],
                        time_minutes = next_arrival,
                        color = data.color
                    })
                end
            end
        end
    end
    
    return arrivals
end

-- Export functions
exports('CreateNavegante', TicketSystem.CreateNavegante)
exports('ValidateTicket', TicketSystem.ValidateTicket)
exports('GetRealTimeArrivals', GetRealTimeArrivals)
exports('SpawnMetroTrain', TransportSimulation.SpawnMetroTrain)

-- Initialize system
CreateThread(function()
    print("🇵🇹 Sistema de Transportes Português carregado!")
    print("🚇 Metro de Lisboa e Porto")
    print("🚂 Comboios CP")
    print("🚌 Autocarros Carris e STCP")
    
    InitializeSchedules()
    
    -- Spawn initial metro trains
    Wait(5000)
    for linha, _ in pairs(TransportSystem.metro_lisboa.linhas) do
        TransportSimulation.SpawnMetroTrain(linha, "forward")
        Wait(2000)
    end
end)

-- Register events
RegisterNetEvent('pt-transport:buyNavegante', function(zone)
    local src = source
    TicketSystem.CreateNavegante(src, zone)
end)

RegisterNetEvent('pt-transport:enterTransport', function(transport_type)
    local src = source
    if TicketSystem.ValidateTicket(src, transport_type) then
        TriggerClientEvent('pt-transport:allowEntry', src)
    end
end)
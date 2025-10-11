-- 🇵🇹 Realistic Company Car Assignment System
-- Only for top management, with realistic Portuguese car models

local QBCore = exports['qb-core']:GetCoreObject()

local CompanyCarSystem = {}

-- Car models by sector and hierarchy
CompanyCarSystem.car_catalog = {
    hospital = {
        director = {model = "passat", label = "VW Passat"},
        subdirector = {model = "megane", label = "Renault Mégane"},
        chief_doctor = {model = "octavia", label = "Skoda Octavia"}
    },
    police = {
        chief = {model = "insignia", label = "Opel Insignia"},
        subchief = {model = "focus", label = "Ford Focus"}
    },
    company = {
        ceo = {model = "passat", label = "VW Passat"},
        director = {model = "corolla", label = "Toyota Corolla"},
        manager = {model = "megane", label = "Renault Mégane"}
    },
    university = {
        rector = {model = "octavia", label = "Skoda Octavia"},
        vice_rector = {model = "corolla", label = "Toyota Corolla"}
    }
}

-- Assign company car based on job and rank
function CompanyCarSystem.AssignCompanyCar(playerId, sector, rank)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false, "Jogador não encontrado" end
    
    local sector_cars = CompanyCarSystem.car_catalog[sector]
    if not sector_cars then return false, "Setor sem carros de empresa" end
    
    local car_info = sector_cars[rank]
    if not car_info then return false, "Cargo não tem direito a carro de empresa" end
    
    -- Give car (spawn or add to garage)
    TriggerEvent('qb-vehicles:server:assignCompanyCar', playerId, car_info.model, car_info.label)
    
    TriggerClientEvent('QBCore:Notify', playerId, 
        string.format("🚗 Carro de empresa atribuído: %s", car_info.label), "success")
    return true, car_info.label
end

-- Export function
exports('AssignCompanyCar', CompanyCarSystem.AssignCompanyCar)

return CompanyCarSystem
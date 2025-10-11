local QBCore = exports['qb-core']:GetCoreObject()

-- Função para verificar se player é admin
local function IsPlayerAdmin(src)
    local player = QBCore.Functions.GetPlayer(src)
    if not player then return false end
    
    local steamId = QBCore.Functions.GetIdentifier(src, 'steam')
    for _, adminId in ipairs(Config.AdminWhitelist) do
        if steamId == adminId then return true end
    end
    
    return player.PlayerData.job.name == 'admin' or QBCore.Functions.HasPermission(src, 'admin')
end

-- Handler de deteções
RegisterNetEvent('pt-anticheat:detection', function(type, value)
    local src = source
    local player = QBCore.Functions.GetPlayer(src)
    if not player then return end
    
    -- Verificar se é admin
    if IsPlayerAdmin(src) then return end
    
    local name = GetPlayerName(src)
    local steamId = QBCore.Functions.GetIdentifier(src, 'steam')
    local license = QBCore.Functions.GetIdentifier(src, 'license')
    
    -- Log da deteção
    print(('[ANTICHEAT] %s (%s) - %s: %s'):format(name, steamId, type, tostring(value)))
    
    -- Registar na base de dados
    MySQL.insert('INSERT INTO anticheat_logs (name, steam_id, license, detection_type, value, timestamp) VALUES (?, ?, ?, ?, ?, NOW())', {
        name, steamId, license, type, tostring(value)
    })
    
    -- Ação baseada na configuração
    if Config.Action == 'kick' then
        DropPlayer(src, '[ANTICHEAT] Deteção: ' .. type)
    elseif Config.Action == 'ban' then
        MySQL.insert('INSERT INTO bans (name, license, discord, ip, reason, expire, bannedby) VALUES (?, ?, ?, ?, ?, ?, ?)', {
            name,
            license,
            QBCore.Functions.GetIdentifier(src, 'discord'),
            QBCore.Functions.GetIdentifier(src, 'ip'),
            'AntiCheat: ' .. type,
            os.time() + Config.BanTime,
            'PT-AntiCheat'
        })
        DropPlayer(src, '[ANTICHEAT] Banido por: ' .. type)
    elseif Config.Action == 'warn' then
        TriggerClientEvent('QBCore:Notify', src, 'Aviso: comportamento suspeito detetado!', 'error')
    end
    
    -- Notificar admins online
    local admins = QBCore.Functions.GetPlayers()
    for _, adminSrc in ipairs(admins) do
        if IsPlayerAdmin(adminSrc) then
            TriggerClientEvent('QBCore:Notify', adminSrc, 
                ('[ANTICHEAT] %s - %s: %s'):format(name, type, tostring(value)), 'error')
        end
    end
end)

-- Verificação de spawn de veículos suspeitos
AddEventHandler('entityCreating', function(entity)
    if not DoesEntityExist(entity) or not IsEntityAVehicle(entity) then return end
    
    local owner = NetworkGetEntityOwner(entity)
    if owner == 0 then return end
    
    local model = GetEntityModel(entity)
    local modelName = GetDisplayNameFromVehicleModel(model)
    
    -- Verificar se é veículo permitido ou player tem job adequado
    local player = QBCore.Functions.GetPlayer(owner)
    if player and player.PlayerData.job then
        local job = player.PlayerData.job.name
        local allowed = Config.AllowedVehicles[job]
        
        if allowed then
            for _, allowedModel in ipairs(allowed) do
                if GetHashKey(allowedModel) == model then
                    return -- Veículo permitido
                end
            end
        end
    end
    
    -- Se chegou aqui, pode ser spawn suspeito
    if not IsPlayerAdmin(owner) then
        TriggerEvent('pt-anticheat:detection', 'vehicle_spawn')
        DeleteEntity(entity) -- Remover veículo
    end
end)
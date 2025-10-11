local QBCore = exports['qb-core']:GetCoreObject()

RegisterNetEvent('pt-informadores:delatar', function(targetId, crime)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    -- Lógica: dar recompensa, notificar polícia, penalizar reputação do delatado
    TriggerClientEvent('QBCore:Notify', src, 'Informação enviada! Se for válida, receberás recompensa.', 'success')
end)

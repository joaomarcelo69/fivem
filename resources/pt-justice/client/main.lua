-- NUI Callback para ações rápidas
RegisterNUICallback('quickAction', function(data, cb)
    if data.action == 'advogado' then
        TriggerServerEvent('pt-justice:requestJustice', 'advogado', 'Pedido rápido de advogado')
    elseif data.action == 'juiz' then
        TriggerServerEvent('pt-justice:requestJustice', 'juiz', 'Pedido rápido de juiz')
    elseif data.action == 'caso_rapido' then
        TriggerServerEvent('pt-justice:requestJustice', 'caso_rapido', 'Caso rápido')
    end
    cb('ok')
end)
local QBCore = exports['qb-core']:GetCoreObject()

-- Comando para pedir justiça
RegisterCommand('justica', function(source, args, rawCommand)
    local caseType = args[1] or 'geral'
    local details = table.concat(args, ' ', 2)
    TriggerServerEvent('pt-justice:requestJustice', caseType, details)
end, false)

RegisterNetEvent('pt-justice:notify', function(msg)
    QBCore.Functions.Notify(msg, 'primary', 8000)
end)

-- NUI Callback para ações rápidas
RegisterNUICallback('quickAction', function(data, cb)
    if data.action == 'bug' then
        TriggerServerEvent('pt-support:requestSupport', 'bug', 'Reportar bug rapidamente')
    elseif data.action == 'ajuda' then
        TriggerServerEvent('pt-support:requestSupport', 'ajuda', 'Pedido rápido de ajuda')
    elseif data.action == 'stuck' then
        TriggerServerEvent('pt-support:requestSupport', 'stuck', 'Estou preso')
    end
    cb('ok')
end)
local QBCore = exports['qb-core']:GetCoreObject()

-- Comando para pedir suporte
RegisterCommand('suporte', function(source, args, rawCommand)
    local issueType = args[1] or 'geral'
    local details = table.concat(args, ' ', 2)
    TriggerServerEvent('pt-support:requestSupport', issueType, details)
end, false)

RegisterNetEvent('pt-support:notify', function(msg)
    QBCore.Functions.Notify(msg, 'primary', 8000)
end)

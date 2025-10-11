local QBCore = exports['qb-core']:GetCoreObject()

RegisterCommand('delatar', function(source, args)
    local targetId = tonumber(args[1])
    local crime = args[2] or 'desconhecido'
    if targetId then
        TriggerServerEvent('pt-informadores:delatar', targetId, crime)
    else
        QBCore.Functions.Notify('Indica o ID do alvo!', 'error')
    end
end, false)

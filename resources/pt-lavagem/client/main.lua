local QBCore = exports['qb-core']:GetCoreObject()

RegisterCommand('lavar', function(source, args)
    local valor = tonumber(args[1])
    if valor then
        TriggerServerEvent('pt-lavagem:lavar', valor)
    else
        QBCore.Functions.Notify('Indica o valor a lavar!', 'error')
    end
end, false)

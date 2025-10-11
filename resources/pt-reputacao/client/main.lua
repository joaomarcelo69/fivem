local QBCore = exports['qb-core']:GetCoreObject()

RegisterCommand('reputacao', function()
    TriggerServerEvent('pt-reputacao:pedir')
end, false)

RegisterNetEvent('pt-reputacao:mostrar', function(rep)
    QBCore.Functions.Notify('A tua reputação: '..rep, 'primary', 8000)
end)

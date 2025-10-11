local QBCore = exports['qb-core']:GetCoreObject()

RegisterCommand('burgershot', function()
    SetNuiFocus(true, true)
    SendNUIMessage({action = 'abrirMenu'})
end, false)

RegisterNUICallback('cozinhar', function(data, cb)
    TriggerServerEvent('pt-burgershot:cozinhar', data.nome)
    cb('ok')
end)

RegisterNUICallback('servir', function(data, cb)
    TriggerServerEvent('pt-burgershot:servir', data.nome, data.targetId)
    cb('ok')
end)

RegisterNUICallback('fecharMenu', function(_, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

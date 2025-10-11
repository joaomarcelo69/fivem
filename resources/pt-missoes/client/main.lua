local QBCore = exports['qb-core']:GetCoreObject()

RegisterCommand('missoes', function()
    SetNuiFocus(true, true)
    SendNUIMessage({action = 'abrirMenu'})
end, false)

RegisterNUICallback('iniciarMissao', function(data, cb)
    TriggerServerEvent('pt-missoes:iniciar', data.nome)
    cb('ok')
end)

RegisterNUICallback('fecharMenu', function(_, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

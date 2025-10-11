local QBCore = exports['qb-core']:GetCoreObject()

RegisterCommand('mercadonegro', function()
    SetNuiFocus(true, true)
    SendNUIMessage({action = 'abrirMenu'})
end, false)

RegisterNUICallback('comprar', function(data, cb)
    TriggerServerEvent('pt-mercado-negro:comprar', data.item)
    cb('ok')
end)

RegisterNUICallback('fecharMenu', function(_, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

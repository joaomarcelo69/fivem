local QBCore = exports['qb-core']:GetCoreObject()

-- Menu de crimes e organizações
RegisterCommand('crime', function()
    SetNuiFocus(true, true)
    SendNUIMessage({action = 'abrirMenu'})
end, false)

RegisterNUICallback('fecharMenu', function(_, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('tentarCrime', function(data, cb)
    TriggerServerEvent('pt-crime:tentarCrime', data.crime)
    cb('ok')
end)

RegisterNUICallback('criarOrg', function(data, cb)
    TriggerServerEvent('criarorg', {data.nome})
    cb('ok')
end)

RegisterNUICallback('entrarOrg', function(data, cb)
    TriggerServerEvent('entrarorg', {data.nome})
    cb('ok')
end)

RegisterNUICallback('sairOrg', function(_, cb)
    TriggerServerEvent('sairorg')
    cb('ok')
end)

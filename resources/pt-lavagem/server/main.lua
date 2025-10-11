local QBCore = exports['qb-core']:GetCoreObject()

RegisterNetEvent('pt-lavagem:lavar', function(valor)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player.Functions.RemoveItem('dinheiro_sujo', valor) then
        local limpo = math.floor(valor * 0.7)
        Player.Functions.AddMoney('bank', limpo)
        TriggerClientEvent('QBCore:Notify', src, 'Lavaste '..valor..'€ e recebeste '..limpo..'€ limpos!', 'success')
    else
        TriggerClientEvent('QBCore:Notify', src, 'Não tens dinheiro sujo suficiente!', 'error')
    end
end)

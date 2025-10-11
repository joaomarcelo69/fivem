local QBCore = exports['qb-core']:GetCoreObject()

local Receitas = {
    burger = {ingredientes = {'pao', 'carne', 'alface', 'queijo'}, tempo = 10},
    batatas = {ingredientes = {'batata'}, tempo = 5},
    sumo = {ingredientes = {'laranja'}, tempo = 4}
}

RegisterNetEvent('pt-burgershot:cozinhar', function(nome)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local receita = Receitas[nome]
    if not receita then return end
    for _, item in ipairs(receita.ingredientes) do
        if not Player.Functions.GetItemByName(item) then
            TriggerClientEvent('QBCore:Notify', src, 'Falta o ingrediente: '..item, 'error')
            return
        end
    end
    for _, item in ipairs(receita.ingredientes) do
        Player.Functions.RemoveItem(item, 1)
    end
    Wait(receita.tempo * 1000)
    Player.Functions.AddItem(nome, 1)
    TriggerClientEvent('QBCore:Notify', src, 'Cozinhaste um '..nome..'!', 'success')
end)

RegisterNetEvent('pt-burgershot:servir', function(nome, targetId)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player.Functions.RemoveItem(nome, 1) then
        local Target = QBCore.Functions.GetPlayer(targetId)
        if Target then
            Target.Functions.AddItem(nome, 1)
            TriggerClientEvent('QBCore:Notify', src, 'Serviste '..nome..' ao cliente!', 'success')
            TriggerClientEvent('QBCore:Notify', targetId, 'Recebeste '..nome..'!', 'success')
        end
    else
        TriggerClientEvent('QBCore:Notify', src, 'Não tens esse prato!', 'error')
    end
end)

local QBCore = exports['qb-core']:GetCoreObject()
local MercadoNegro = {}

MercadoNegro.Itens = {
    {nome = 'arma_pistola', preco = 5000, reputacao = 10},
    {nome = 'arma_smg', preco = 15000, reputacao = 30},
    {nome = 'lockpick', preco = 800, reputacao = 0},
    {nome = 'drill', preco = 3000, reputacao = 5},
    {nome = 'colete', preco = 4000, reputacao = 15}
}

RegisterNetEvent('pt-mercado-negro:comprar', function(itemNome)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local rep = exports['pt-reputacao']:Obter(Player.PlayerData.citizenid)
    for _, item in ipairs(MercadoNegro.Itens) do
        if item.nome == itemNome then
            if rep < item.reputacao then
                TriggerClientEvent('QBCore:Notify', src, 'Reputação insuficiente!', 'error')
                return
            end
            if Player.Functions.RemoveMoney('bank', item.preco) then
                Player.Functions.AddItem(item.nome, 1)
                TriggerClientEvent('QBCore:Notify', src, 'Compraste '..item.nome..'!', 'success')
            else
                TriggerClientEvent('QBCore:Notify', src, 'Dinheiro insuficiente!', 'error')
            end
            return
        end
    end
end)

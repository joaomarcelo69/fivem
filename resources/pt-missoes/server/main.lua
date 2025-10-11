local QBCore = exports['qb-core']:GetCoreObject()
local Missoes = {}

Missoes.Lista = {
    {nome = 'Roubo a Loja', tipo = 'crime', recompensa = 2000, reputacao = 2},
    {nome = 'Roubo a Banco', tipo = 'crime', recompensa = 10000, reputacao = 8},
    {nome = 'Entrega Ilegal', tipo = 'crime', recompensa = 3000, reputacao = 3},
    {nome = 'Captura de Criminoso', tipo = 'policia', recompensa = 2500, reputacao = 2}
}

RegisterNetEvent('pt-missoes:iniciar', function(nome)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    for _, missao in ipairs(Missoes.Lista) do
        if missao.nome == nome then
            -- Lógica de missão (simplificada)
            TriggerClientEvent('QBCore:Notify', src, 'Missão iniciada: '..nome, 'primary')
            -- Ao completar:
            -- exports['pt-reputacao']:Adicionar(Player.PlayerData.citizenid, missao.reputacao, 'Missão: '..nome)
            -- Player.Functions.AddMoney('bank', missao.recompensa)
            return
        end
    end
end)

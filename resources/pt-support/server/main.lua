local QBCore = exports['qb-core']:GetCoreObject()

-- Sistema de Suporte Inteligente (Fallback IA/NPC)
local SupportAI = {}

-- Verifica se há staff de suporte online
function SupportAI.HasHumanStaff()
    local players = QBCore.Functions.GetQBPlayers()
    for _, Player in pairs(players) do
        local group = QBCore.Functions.GetPermission(Player.PlayerData.source)
        if group == 'admin' or group == 'moderator' or group == 'helper' then
            return true
        end
    end
    return false
end

-- Processa pedido de suporte
RegisterNetEvent('pt-support:requestSupport', function(issueType, details)
    local src = source
    if SupportAI.HasHumanStaff() then
        -- Encaminhar para staff humano
        TriggerClientEvent('pt-support:notify', src, 'O teu pedido foi encaminhado para um staff online.')
        -- Aqui pode-se adicionar lógica para notificar staff
    else
        -- Fallback IA/NPC
        TriggerClientEvent('pt-support:notify', src, 'Nenhum staff disponível. A IA irá ajudar-te!')
        SupportAI.ProcessSupportAI(src, issueType, details)
    end
end)

function SupportAI.ProcessSupportAI(src, issueType, details)
    -- Simulação de resposta automática
    Wait(4000)
    TriggerClientEvent('pt-support:notify', src, 'A IA analisou o teu pedido e forneceu uma solução automática.')
    -- Aqui pode-se expandir lógica de soluções, logs, etc.
end

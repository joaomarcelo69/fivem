local QBCore = exports['qb-core']:GetCoreObject()

-- Sistema de Justiça Inteligente (Fallback IA/NPC)
local JusticeAI = {}

-- Verifica se há juiz ou advogado online
function JusticeAI.HasHumanStaff()
    local players = QBCore.Functions.GetQBPlayers()
    for _, Player in pairs(players) do
        local job = Player.PlayerData.job.name
        if job == 'judge' or job == 'lawyer' then
            return true
        end
    end
    return false
end

-- Processa pedido de justiça
RegisterNetEvent('pt-justice:requestJustice', function(caseType, details)
    local src = source
    if JusticeAI.HasHumanStaff() then
        -- Encaminhar para staff humano
        TriggerClientEvent('pt-justice:notify', src, 'O teu caso foi encaminhado para um juiz/advogado online.')
        -- Aqui pode-se adicionar lógica para notificar staff
    else
        -- Fallback IA/NPC
        TriggerClientEvent('pt-justice:notify', src, 'Nenhum juiz/advogado disponível. A IA irá analisar o teu caso!')
        JusticeAI.ProcessCaseAI(src, caseType, details)
    end
end)

function JusticeAI.ProcessCaseAI(src, caseType, details)
    -- Simulação de decisão automática
    Wait(5000)
    TriggerClientEvent('pt-justice:notify', src, 'A IA analisou o teu caso e tomou uma decisão automática.')
    -- Aqui pode-se expandir lógica de decisões, logs, etc.
end

local QBCore = exports['qb-core']:GetCoreObject()

local function logHeal(msg)
    print('[AUTOHEAL] '..msg)
    -- Aqui pode-se integrar com Discord webhook
end

-- Monitorização de erros/crashes
CreateThread(function()
    while true do
        Wait(10000)
        local errors = GetConvar('last_error', '')
        if errors ~= '' then
            logHeal('Erro detetado: '..errors)
            -- Tentar auto-corrigir
            if errors:find('resource') then
                local resource = errors:match('resource ([^ ]+)')
                if resource then
                    logHeal('A reiniciar recurso: '..resource)
                    ExecuteCommand('restart '..resource)
                end
            end
            -- Limpar erro
            SetConvar('last_error', '')
        end
    end
end)

-- Monitorização de scripts parados
CreateThread(function()
    while true do
        Wait(60000)
        local resources = GetNumResources()
        for i=0,resources-1 do
            local res = GetResourceByFindIndex(i)
            if GetResourceState(res) == 'stopped' then
                logHeal('Recurso parado: '..res..' - a reiniciar')
                ExecuteCommand('restart '..res)
            end
        end
    end
end)

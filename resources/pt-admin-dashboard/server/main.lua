local QBCore = exports['qb-core']:GetCoreObject()

-- WebSocket ou HTTP para dashboard (exemplo simplificado)
local dashboardClients = {}

RegisterCommand('admindash', function(source)
    if source == 0 or QBCore.Functions.HasPermission(source, 'admin') then
        TriggerClientEvent('pt-admin-dashboard:open', source)
    end
end, false)

-- Exemplo: Enviar alertas em tempo real para dashboard
function SendDashboardAlert(type, message)
    for _, src in ipairs(dashboardClients) do
        TriggerClientEvent('pt-admin-dashboard:alert', src, type, message)
    end
end

RegisterNetEvent('pt-admin-dashboard:register')
AddEventHandler('pt-admin-dashboard:register', function()
    local src = source
    table.insert(dashboardClients, src)
end)

RegisterNetEvent('pt-admin-dashboard:unregister')
AddEventHandler('pt-admin-dashboard:unregister', function()
    local src = source
    for i, v in ipairs(dashboardClients) do
        if v == src then table.remove(dashboardClients, i) break end
    end
end)

-- Exemplo: Receber logs de outros sistemas
RegisterNetEvent('pt-admin-dashboard:log')
AddEventHandler('pt-admin-dashboard:log', function(type, message)
    SendDashboardAlert(type, message)
end)

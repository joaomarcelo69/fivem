local QBCore = exports['qb-core']:GetCoreObject()
local oxmysql = exports['oxmysql']

-- Log de transferências suspeitas e duplicação
function LogInventoryEvent(type, src, item, amount, target)
    local name = GetPlayerName(src)
    local msg = string.format('[%s] %s tentou %s %d x %s para %s', os.date('%d/%m/%Y %H:%M:%S'), name, type, amount, item, target or '-')
    print(msg)
    -- Enviar para Discord ou dashboard
    TriggerEvent('pt-admin-dashboard:log', 'warning', msg)
end

-- Hook em eventos de inventário (exemplo para QBCore)
AddEventHandler('qb-inventory:server:GiveItem', function(src, item, amount, target)
    if amount > 10 then -- Limite de transferência
        LogInventoryEvent('transferir', src, item, amount, target)
    end
end)

AddEventHandler('qb-inventory:server:RemoveItem', function(src, item, amount, target)
    if amount > 10 then
        LogInventoryEvent('remover', src, item, amount, target)
    end
end)

-- Detectar duplicação (exemplo simplificado)
AddEventHandler('qb-inventory:server:ItemDuplicated', function(src, item)
    LogInventoryEvent('duplicar', src, item, 1)
end)

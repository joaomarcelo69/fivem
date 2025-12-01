local isOpen = false
local lastPayload = nil

local function openInventory()
    if isOpen then return end
    isOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'inventory:visible', visible = true })
    TriggerServerEvent('rp_inventory:request')
end

local function closeInventory()
    if not isOpen then return end
    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'inventory:visible', visible = false })
end

RegisterCommand('inventario', function()
    if isOpen then
        closeInventory()
    else
        openInventory()
    end
end, false)

RegisterKeyMapping('inventario', 'Abrir inventário pessoal', 'keyboard', 'i')

RegisterNetEvent('rp_inventory:sync', function(data)
    lastPayload = data
    if data then
        SendNUIMessage({ action = 'inventory:update', payload = data })
        if data.summary and isOpen then
            TriggerEvent('chat:addMessage', {
                color = { 37, 188, 214 },
                multiline = false,
                args = {
                    'Inventário',
                    string.format('Peso %s/%s kg | Espaços %d/%d', data.summary.weight, data.summary.maxWeight, data.summary.usedSlots, data.summary.maxSlots)
                }
            })
        end
    end
end)

RegisterNetEvent('rp_inventory:toggle', function()
    if isOpen then
        closeInventory()
    else
        openInventory()
    end
end)

RegisterNUICallback('inventory:close', function(_, cb)
    closeInventory()
    cb('ok')
end)

RegisterNUICallback('inventory:drop', function(data, cb)
    if data and data.slot and data.count then
        TriggerServerEvent('rp_inventory:drop', data.slot, data.count)
    end
    cb('ok')
end)

RegisterNUICallback('inventory:use', function(data, cb)
    if data and data.slot then
        TriggerServerEvent('rp_inventory:use', data.slot)
    end
    cb('ok')
end)

AddEventHandler('onClientResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    if isOpen then
        closeInventory()
    end
end)

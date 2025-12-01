local RP = nil
local InventoryConfig = nil
local Inventories = {}

local function ensureCore()
    if RP then
        return
    end

    RP = _G.RP_CORE
    if not RP then
        print('^1[rp_inventory]^7 RP core não carregado ainda.')
        return
    end

    InventoryConfig = RP.config and RP.config.Inventory or {}
end

local function roundWeight(value)
    local precision = (InventoryConfig and InventoryConfig.weightPrecision) or 1
    local multiplier = 10 ^ precision
    return math.floor((value or 0) * multiplier + 0.5) / multiplier
end

local function metadataKey(metadata)
    if not metadata or type(metadata) ~= 'table' then
        return nil
    end

    if next(metadata) == nil then
        return nil
    end

    return json.encode(metadata)
end

local function ensureState(source)
    ensureCore()

    if not RP then
        return nil
    end

    local player = RP.ensurePlayer and RP.ensurePlayer(source)
    if not player then
        return nil
    end

    if not player.inventory or type(player.inventory) ~= 'table' then
        player.inventory = {}
    end

    local state = player.inventory
    state.slots = state.slots or {}
    state.maxSlots = InventoryConfig and InventoryConfig.baseSlots or (state.maxSlots or 24)
    state.maxWeight = InventoryConfig and InventoryConfig.maxWeight or (state.maxWeight or 50.0)
    state.usedSlots = state.usedSlots or 0
    state.weight = state.weight or 0

    Inventories[source] = state

    return state, player
end

local function persistInventory(source, state, player)
    ensureCore()

    if not RP then
        return
    end

    player = player or (RP.ensurePlayer and RP.ensurePlayer(source))
    if not player or not player.identifier then
        return
    end

    state = state or player.inventory
    if not state then
        return
    end

    if RP.database and RP.database.saveInventory then
        RP.database.saveInventory(player.identifier, player.slot, state)
    elseif RP.database and RP.database.savePlayer then
        RP.database.savePlayer(player)
    end
end

local function findStackSlot(state, itemName, key)
    for slot, entry in pairs(state.slots) do
        if entry.name == itemName then
            if (entry.metaKey == key) and not entry.unique and entry.count < (entry.stack or 1) then
                return slot, entry
            end
        end
    end
    return nil, nil
end

local function nextFreeSlot(state)
    for slot = 1, state.maxSlots do
        if not state.slots[slot] then
            return slot
        end
    end
    return nil
end

local function recalc(state)
    local totalWeight = 0
    local usedSlots = 0

    for slot, entry in pairs(state.slots) do
        if not entry or entry.count <= 0 then
            state.slots[slot] = nil
        else
            local itemCfg = InventoryConfig.Items and InventoryConfig.Items[entry.name]
            if itemCfg then
                entry.stack = itemCfg.stack or InventoryConfig.defaultStack or 1
                entry.label = itemCfg.label
                entry.description = itemCfg.description
                entry.icon = itemCfg.icon
                entry.category = itemCfg.category
                entry.quality = entry.quality or itemCfg.quality or 100
                entry.unique = itemCfg.unique or false
                entry.consumable = itemCfg.consumable ~= false
                entry.weight = itemCfg.weight or 0
                entry.effects = itemCfg.effects or {}
                entry.catalogMetadata = itemCfg.metadata or {}
            else
                entry.weight = entry.weight or 0
            end

            entry.totalWeight = roundWeight((entry.weight or 0) * entry.count)
            usedSlots = usedSlots + 1
            totalWeight = totalWeight + (entry.weight or 0) * entry.count
        end
    end

    state.weight = roundWeight(totalWeight)
    state.usedSlots = usedSlots
end

local function hasUnique(state, itemName)
    for _, entry in pairs(state.slots) do
        if entry.name == itemName then
            return true
        end
    end
    return false
end

local function buildClientPayload(state)
    recalc(state)

    local items = {}
    for slot, entry in pairs(state.slots) do
        local categoryInfo = nil
        if InventoryConfig and InventoryConfig.Categories then
            categoryInfo = InventoryConfig.Categories[entry.category or '']
        end

        table.insert(items, {
            slot = slot,
            name = entry.name,
            label = entry.label or entry.name,
            description = entry.description,
            count = entry.count,
            stack = entry.stack,
            weight = roundWeight(entry.weight or 0),
            totalWeight = entry.totalWeight,
            category = entry.category,
            categoryLabel = categoryInfo and categoryInfo.label or nil,
            categoryColour = categoryInfo and categoryInfo.colour or nil,
            icon = entry.icon,
            quality = entry.quality,
            metadata = entry.metadata or {},
            catalogMetadata = entry.catalogMetadata or {},
            consumable = entry.consumable,
            effects = entry.effects or {}
        })
    end

    if InventoryConfig and InventoryConfig.autoSort then
        table.sort(items, function(a, b)
            if a.category == b.category then
                return (a.label or '') < (b.label or '')
            end
            return (a.category or '') < (b.category or '')
        end)
    end

    return {
        summary = {
            weight = state.weight,
            maxWeight = state.maxWeight,
            usedSlots = state.usedSlots,
            maxSlots = state.maxSlots
        },
        items = items,
        categories = InventoryConfig and InventoryConfig.Categories or {}
    }
end

local function syncInventory(source)
    local state = Inventories[source]
    if not state then return end

    TriggerClientEvent('rp_inventory:sync', source, buildClientPayload(state))
end

local function copyMetadata(metadata)
    local result = {}
    for key, value in pairs(metadata or {}) do
        result[key] = value
    end
    return result
end

local function addItem(source, itemName, count, metadata)
    ensureCore()

    if not RP then
        return false, 'core_missing'
    end

    count = math.floor(tonumber(count) or 0)
    if count <= 0 then
        return false, 'invalid_count'
    end

    local state, player = ensureState(source)
    if not state then
        return false, 'player_missing'
    end

    recalc(state)

    local itemCfg = InventoryConfig and InventoryConfig.Items and InventoryConfig.Items[itemName]
    if not itemCfg then
        return false, _U('inventory_not_found')
    end

    if itemCfg.unique and hasUnique(state, itemName) then
        return false, _U('inventory_unique_restricted', itemCfg.label)
    end

    metadata = metadata or {}
    local metaCopy = copyMetadata(metadata)
    local key = metadataKey(metadata)

    local additionalWeight = (itemCfg.weight or 0) * count
    if state.weight + additionalWeight > state.maxWeight + 0.001 then
        return false, _U('inventory_weight_exceeded', roundWeight(state.weight + additionalWeight - state.maxWeight))
    end

    local remaining = count
    local maxStack = itemCfg.stack or InventoryConfig.defaultStack or 1

    local stackSlot, stackEntry = findStackSlot(state, itemName, key)
    if stackEntry then
        local available = math.max(0, (stackEntry.stack or maxStack) - stackEntry.count)
        if available > 0 then
            local toAdd = math.min(available, remaining)
            stackEntry.count = stackEntry.count + toAdd
            stackEntry.metadata = metaCopy
            stackEntry.metaKey = key
            remaining = remaining - toAdd
        end
    end

    while remaining > 0 do
        if state.usedSlots >= state.maxSlots then
            return false, _U('inventory_no_space')
        end

        local slot = nextFreeSlot(state)
        if not slot then
            return false, _U('inventory_no_space')
        end

        local toInsert = math.min(maxStack, remaining)
        state.slots[slot] = {
            name = itemName,
            label = itemCfg.label,
            description = itemCfg.description,
            count = toInsert,
            stack = maxStack,
            metadata = copyMetadata(metaCopy),
            metaKey = key,
            weight = itemCfg.weight,
            icon = itemCfg.icon,
            category = itemCfg.category,
            quality = itemCfg.quality or 100,
            unique = itemCfg.unique or false,
            consumable = itemCfg.consumable ~= false,
            effects = itemCfg.effects or {},
            catalogMetadata = itemCfg.metadata or {}
        }
        remaining = remaining - toInsert
        state.usedSlots = state.usedSlots + 1
    end

    recalc(state)
    syncInventory(source)
    persistInventory(source, state, player)

    TriggerClientEvent('rp_core:notify', source, _U('inventory_item_added', count, itemCfg.label), 'success')
    return true
end

local function removeFromSlot(state, slot, count)
    local entry = state.slots[slot]
    if not entry then
        return false, _U('inventory_not_found')
    end

    local removeAmount = math.min(entry.count, math.floor(count))
    local snapshot = {
        name = entry.name,
        label = entry.label,
        metadata = copyMetadata(entry.metadata or {}),
        category = entry.category
    }

    entry.count = entry.count - removeAmount
    if entry.count <= 0 then
        state.slots[slot] = nil
    end

    recalc(state)
    return true, snapshot, removeAmount
end

local function useItem(source, slot)
    local state, player = ensureState(source)
    if not state then return end

    local entry = state.slots[slot]
    if not entry then
        TriggerClientEvent('rp_core:notify', source, _U('inventory_not_found'), 'error')
        return
    end

    if entry.consumable == false then
        TriggerClientEvent('rp_core:notify', source, _U('inventory_not_found'), 'error')
        return
    end

    local itemCfg = InventoryConfig.Items[entry.name]
    if not itemCfg then
        TriggerClientEvent('rp_core:notify', source, _U('inventory_not_found'), 'error')
        return
    end

    local beforeStatus = {}
    local currentStatus = player.status or {}
    for key, value in pairs(currentStatus) do
        beforeStatus[key] = value
    end

    if itemCfg.effects then
        for statusName, delta in pairs(itemCfg.effects) do
            if type(delta) == 'number' then
                local newValue = (currentStatus[statusName] or 0) + delta
                if statusName == 'stress' then
                    newValue = math.max(0, math.min(100, newValue))
                else
                    newValue = math.max(0, math.min(100, newValue))
                end
                currentStatus[statusName] = newValue
            end
        end

        if RP.setStatus then
            RP.setStatus(source, currentStatus)
        end
    end

    local success = select(1, removeFromSlot(state, slot, 1))
    if success then
        syncInventory(source)
        persistInventory(source, state, player)
        TriggerClientEvent('rp_core:notify', source, _U('inventory_item_consumed', itemCfg.label), 'success')

        local hunger = currentStatus.hunger or 0
        local thirst = currentStatus.thirst or 0
        local stress = currentStatus.stress or 0
        TriggerClientEvent('rp_core:notify', source, _U('inventory_use_effects', hunger, thirst, stress), 'info')
    end
end

RegisterNetEvent('rp_inventory:request', function()
    local src = source
    local state = ensureState(src)
    if not state then return end

    syncInventory(src)
end)

RegisterNetEvent('rp_inventory:drop', function(slot, count)
    local src = source
    local state = ensureState(src)
    if not state then return end

    slot = tonumber(slot)
    count = math.floor(tonumber(count) or 1)
    if slot == nil or count <= 0 then return end

    local success, entry, removed = removeFromSlot(state, slot, count)
    if success then
        syncInventory(src)
        if entry then
            TriggerClientEvent('rp_core:notify', src, _U('inventory_item_removed', removed, entry.label or entry.name), 'warning')
        end
        persistInventory(src, state)
    end
end)

RegisterNetEvent('rp_inventory:use', function(slot)
    local src = source
    useItem(src, tonumber(slot))
end)

AddEventHandler('playerDropped', function()
    local src = source
    local state = Inventories[src]
    if state then
        persistInventory(src, state)
    end
    Inventories[src] = nil
end)

AddEventHandler('rp_core:playerCreated', function(source, player)
    ensureState(source)
    syncInventory(source)
end)

AddEventHandler('rp_core:playerLoaded', function(source)
    ensureState(source)
    syncInventory(source)
end)

exports('AddItem', addItem)
exports('RemoveItem', function(source, slot, count)
    local state = ensureState(source)
    if not state then return false, _U('inventory_not_found') end

    slot = tonumber(slot)
    if not slot then return false, _U('inventory_not_found') end

    count = math.floor(tonumber(count) or 1)
    if count <= 0 then return false, _U('inventory_not_found') end

    local success, entry, removed = removeFromSlot(state, slot, count)
    if success then
        syncInventory(source)
        persistInventory(source, state)
        return true, entry, removed
    end

    return false, _U('inventory_not_found')
end)

exports('GetInventory', function(source)
    local state = ensureState(source)
    if not state then return nil end
    return buildClientPayload(state)
end)

exports('HasItem', function(source, itemName)
    local state = ensureState(source)
    if not state then return false end

    for _, entry in pairs(state.slots) do
        if entry.name == itemName then
            return true, entry.count
        end
    end

    return false, 0
end)

RegisterCommand('daritem', function(source, args)
    ensureCore()
    if not RP or not RP.isManagement or not RP.isManagement(source) then
        TriggerClientEvent('rp_core:notify', source, _U('admin_only'), 'error')
        return
    end

    local target = tonumber(args[1] or '')
    local item = args[2]
    local quantity = tonumber(args[3] or '1') or 1

    if not target or not item then
        TriggerClientEvent('rp_core:notify', source, 'Uso: /daritem <id> <item> [quantidade]', 'error')
        return
    end

    local ok, message = addItem(target, item, quantity, {})
    if not ok then
        TriggerClientEvent('rp_core:notify', source, message or 'Erro ao entregar item.', 'error')
        return
    end

    local targetName = GetPlayerName(target) or target
    local itemCfg = InventoryConfig.Items[item]
    TriggerClientEvent('rp_core:notify', source, _U('inventory_admin_give', quantity, itemCfg.label, targetName), 'success')
    TriggerClientEvent('rp_core:notify', target, _U('inventory_admin_receive', quantity, itemCfg.label), 'success')
end, false)

RegisterCommand('limparitem', function(source, args)
    ensureCore()
    if not RP or not RP.isManagement or not RP.isManagement(source) then
        TriggerClientEvent('rp_core:notify', source, _U('admin_only'), 'error')
        return
    end

    local target = tonumber(args[1] or '')
    local slot = tonumber(args[2] or '')
    if not target or not slot then
        TriggerClientEvent('rp_core:notify', source, 'Uso: /limparitem <id> <slot>', 'error')
        return
    end

    local state = ensureState(target)
    if not state then
        TriggerClientEvent('rp_core:notify', source, _U('inventory_not_found'), 'error')
        return
    end

    local entry = state.slots[slot]
    if not entry then
        TriggerClientEvent('rp_core:notify', source, _U('inventory_not_found'), 'error')
        return
    end

    local _, removedEntry, removedCount = removeFromSlot(state, slot, entry.count)
    if removedEntry then
        syncInventory(target)
        persistInventory(target, state)
        local targetName = GetPlayerName(target) or target
        TriggerClientEvent('rp_core:notify', source, _U('inventory_admin_remove', removedCount, removedEntry.label or removedEntry.name, targetName), 'warning')
    end
end, false)

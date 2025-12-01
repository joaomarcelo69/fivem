local config = HousingConfig or {}
local RP = nil
local Ownership = {}

local function ensureCore()
    if RP then
        return RP
    end

    RP = _G.RP_CORE
    return RP
end

local function getDatabase()
    ensureCore()
    if RP and RP.database then
        return RP.database
    end
    return nil
end

local function loadOwnership()
    local db = getDatabase()
    if db and db.loadPropertyOwnership then
        Ownership = db.loadPropertyOwnership() or {}
    end
end

local function notify(source, message, messageType)
    TriggerClientEvent('rp_core:notify', source, message, messageType or 'info')
end

local function getProperty(propertyId)
    return config.Properties and config.Properties[propertyId]
end

local function isOwner(player, propertyId)
    local record = Ownership[propertyId]
    return record and record.identifier == player.identifier
end

local function isNearProperty(source, propertyConfig)
    if not propertyConfig or not propertyConfig.coords then
        return true
    end

    local ped = GetPlayerPed(source)
    if not DoesEntityExist(ped) then
        return false
    end

    local playerCoords = GetEntityCoords(ped)
    local distance = #(playerCoords - propertyConfig.coords)
    return distance <= (config.StorageRadius or 8.0)
end

local function ensureStorage(record)
    if not record.storage or type(record.storage) ~= 'table' then
        record.storage = {}
    end
    return record.storage
end

local function persistStorage(propertyId, record)
    local db = getDatabase()
    if not db then
        return
    end

    if db.savePropertyStorage then
        db.savePropertyStorage(propertyId, record.storage or {})
    elseif db.setPropertyOwnership then
        db.setPropertyOwnership(propertyId, record)
    end
end

local function persistOwnership(propertyId, record)
    local db = getDatabase()
    if db and db.setPropertyOwnership then
        db.setPropertyOwnership(propertyId, record)
    end
end

local function formatCurrency(amount)
    return string.format('%.0f', math.floor(amount + 0.5))
end

local function purchaseProperty(source, propertyId)
    local RPcore = ensureCore()
    local property = getProperty(propertyId)
    if not property then
        notify(source, _U('housing_unknown_property'), 'error')
        return
    end

    local player = RPcore and RPcore.ensurePlayer and RPcore.ensurePlayer(source)
    if not player then
        return
    end

    if Ownership[propertyId] then
        notify(source, _U('housing_already_owned'), 'error')
        return
    end

    if player.bank < property.price then
        notify(source, _U('housing_insufficient_funds', formatCurrency(property.price)), 'error')
        return
    end

    local ok, reason = RPcore.addMoney(source, -property.price, 'bank', { notify = false })
    if not ok then
        notify(source, reason or _U('housing_payment_failed'), 'error')
        return
    end

    local dueDate = os.date('%Y-%m-%d', os.time() + (config.TaxIntervalDays or 7) * 24 * 60 * 60)
    local record = {
        identifier = player.identifier,
        citizenId = player.citizenId,
        firstname = player.firstname,
        lastname = player.lastname,
        purchasePrice = property.price,
        taxDue = dueDate,
        storage = {}
    }

    Ownership[propertyId] = record
    persistOwnership(propertyId, record)

    local municipalCut = math.floor(property.price * (config.TaxRate or 0.01))
    if municipalCut > 0 and RPcore.adjustLedger then
        RPcore.adjustLedger('municipal', municipalCut)
    end

    notify(source, _U('housing_purchase_success', property.label, formatCurrency(property.price)), 'success')
    TriggerClientEvent('habitacao:setWaypoint', source, property.coords, property.label)
    TriggerEvent('rp_housing:propertyPurchased', source, propertyId, record)
end

local function payPropertyTax(source, propertyId)
    local RPcore = ensureCore()
    local property = getProperty(propertyId)
    if not property then
        notify(source, _U('housing_unknown_property'), 'error')
        return
    end

    local player = RPcore and RPcore.ensurePlayer and RPcore.ensurePlayer(source)
    if not player then
        return
    end

    local record = Ownership[propertyId]
    if not record or record.identifier ~= player.identifier then
        notify(source, _U('housing_not_owner'), 'error')
        return
    end

    local taxAmount = math.max(50, math.floor(property.price * (config.TaxRate or 0.01)))
    local ok, reason = RPcore.addMoney(source, -taxAmount, 'bank', { notify = false })
    if not ok then
        notify(source, reason or _U('housing_payment_failed'), 'error')
        return
    end

    local newDue = os.date('%Y-%m-%d', os.time() + (config.TaxIntervalDays or 7) * 24 * 60 * 60)
    record.taxDue = newDue
    persistOwnership(propertyId, record)

    local db = getDatabase()
    if db and db.logPropertyPayment then
        db.logPropertyPayment(propertyId, player.identifier, taxAmount)
    end

    if RPcore.adjustLedger then
        RPcore.adjustLedger('municipal', taxAmount)
    end

    notify(source, _U('housing_tax_paid', property.label, formatCurrency(taxAmount), newDue), 'success')
end

local function listProperties(source)
    if source == 0 then
        print('--- Imóveis disponíveis ---')
        for id, data in pairs(config.Properties or {}) do
            local owned = Ownership[id] ~= nil and '[OCUPADO]' or '[LIVRE]'
            print(('%s %s — %s€'):format(owned, data.label, formatCurrency(data.price)))
        end
        return
    end

    for id, data in pairs(config.Properties or {}) do
        local status = Ownership[id] and _U('housing_status_taken') or _U('housing_status_available')
        notify(source, _U('housing_listing', id, data.label, formatCurrency(data.price), status), Ownership[id] and 'error' or 'info')
    end

    notify(source, _U('housing_listing_hint'), 'success')
end

local function listOwned(source)
    local RPcore = ensureCore()
    local player = RPcore and RPcore.ensurePlayer and RPcore.ensurePlayer(source)
    if not player then
        return
    end

    local ownedAny = false
    for id, record in pairs(Ownership) do
        if record.identifier == player.identifier then
            ownedAny = true
            local property = getProperty(id)
            notify(source, _U('housing_owned_entry', property and property.label or id, record.taxDue or 'N/A'), 'info')
        end
    end

    if not ownedAny then
        notify(source, _U('housing_none_owned'), 'warning')
    end
end

local function storeItem(source, propertyId, slot, quantity)
    local RPcore = ensureCore()
    local property = getProperty(propertyId)
    if not property then
        notify(source, _U('housing_unknown_property'), 'error')
        return
    end

    local player = RPcore and RPcore.ensurePlayer and RPcore.ensurePlayer(source)
    if not player then
        return
    end

    local record = Ownership[propertyId]
    if not record or record.identifier ~= player.identifier then
        notify(source, _U('housing_not_owner'), 'error')
        return
    end

    if not isNearProperty(source, property) then
        notify(source, _U('housing_not_near'), 'error')
        return
    end

    slot = tonumber(slot)
    quantity = math.max(1, math.floor(tonumber(quantity) or 1))
    if not slot then
        notify(source, _U('housing_storage_invalid'), 'error')
        return
    end

    local success, entry, removed = exports['inventory']:RemoveItem(source, slot, quantity)
    if not success or not entry or removed <= 0 then
        notify(source, _U('housing_storage_failed'), 'error')
        return
    end

    entry.count = removed
    entry.storedAt = os.date('%d/%m/%Y %H:%M')

    local storage = ensureStorage(record)
    table.insert(storage, entry)
    persistStorage(propertyId, record)

    notify(source, _U('housing_storage_stored', removed, entry.label or entry.name, property.label), 'success')
end

local function withdrawItem(source, propertyId, itemName, quantity)
    local RPcore = ensureCore()
    local property = getProperty(propertyId)
    if not property then
        notify(source, _U('housing_unknown_property'), 'error')
        return
    end

    local player = RPcore and RPcore.ensurePlayer and RPcore.ensurePlayer(source)
    if not player then
        return
    end

    local record = Ownership[propertyId]
    if not record or record.identifier ~= player.identifier then
        notify(source, _U('housing_not_owner'), 'error')
        return
    end

    if not isNearProperty(source, property) then
        notify(source, _U('housing_not_near'), 'error')
        return
    end

    quantity = math.max(1, math.floor(tonumber(quantity) or 1))
    itemName = tostring(itemName or '')
    if itemName == '' then
        notify(source, _U('housing_storage_invalid'), 'error')
        return
    end

    local storage = ensureStorage(record)
    local remaining = quantity
    local index = 1

    while index <= #storage and remaining > 0 do
        local entry = storage[index]
        if entry.name == itemName then
            local take = math.min(entry.count or 0, remaining)
            if take > 0 then
                local ok = exports['inventory']:AddItem(source, entry.name, take, entry.metadata or {})
                if not ok then
                    notify(source, _U('housing_storage_full'), 'error')
                    return
                end

                entry.count = (entry.count or 0) - take
                remaining = remaining - take
                if entry.count <= 0 then
                    table.remove(storage, index)
                    index = index - 1
                end
            end
        end
        index = index + 1
    end

    if remaining == quantity then
        notify(source, _U('housing_storage_empty'), 'error')
        return
    end

    persistStorage(propertyId, record)
    notify(source, _U('housing_storage_withdrawn', quantity - remaining, itemName, property.label), 'success')
end

RegisterNetEvent('habitacao:comprar', function(propertyId)
    purchaseProperty(source, tostring(propertyId))
end)

RegisterNetEvent('habitacao:pagarImposto', function(propertyId)
    payPropertyTax(source, tostring(propertyId))
end)

RegisterNetEvent('habitacao:guardar', function(propertyId, slot, quantity)
    storeItem(source, tostring(propertyId), slot, quantity)
end)

RegisterNetEvent('habitacao:retirar', function(propertyId, itemName, quantity)
    withdrawItem(source, tostring(propertyId), itemName, quantity)
end)

RegisterCommand('casas', function(source)
    listProperties(source)
end, false)

RegisterCommand('minhacasa', function(source)
    listOwned(source)
end, false)

RegisterCommand('comprarcasa', function(source, args)
    purchaseProperty(source, tostring(args[1] or ''))
end, false)

RegisterCommand('pagarimposto', function(source, args)
    payPropertyTax(source, tostring(args[1] or ''))
end, false)

RegisterCommand('guardarimovel', function(source, args)
    storeItem(source, tostring(args[1] or ''), args[2], args[3])
end, false)

RegisterCommand('retirarimovel', function(source, args)
    withdrawItem(source, tostring(args[1] or ''), args[2], args[3])
end, false)

AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    ensureCore()
    loadOwnership()
end)

AddEventHandler('rp_core:databaseReady', function()
    loadOwnership()
end)

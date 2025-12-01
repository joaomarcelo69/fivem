local config = CommerceConfig or {}
local RP = nil
local Businesses = {}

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

local function round(amount)
    if amount >= 0 then
        return math.floor(amount + 0.5)
    else
        return -math.floor(math.abs(amount) + 0.5)
    end
end

local function formatCurrency(amount)
    return string.format('%.0f', round(amount))
end

local function ensureBusinessState(shopId)
    local cfg = config.Shops and config.Shops[shopId]
    if not cfg then
        return nil
    end

    if Businesses[shopId] then
        local state = Businesses[shopId]
        state.stock = state.stock or {}
        state.ledger = state.ledger or { sales = 0, tax = 0, municipal = 0 }
        for item, itemCfg in pairs(cfg.items or {}) do
            if state.stock[item] == nil then
                state.stock[item] = itemCfg.stock or 0
            end
        end
        return state
    end

    local state = {
        label = cfg.label,
        balance = 0,
        stock = {},
        ledger = { sales = 0, tax = 0, municipal = 0 }
    }

    for item, itemCfg in pairs(cfg.items or {}) do
        state.stock[item] = itemCfg.stock or 0
    end

    Businesses[shopId] = state
    return state
end

local function persistBusiness(shopId)
    local db = getDatabase()
    if not db then
        return
    end

    if db.saveBusiness then
        db.saveBusiness(shopId, Businesses[shopId])
    end
end

local function loadBusinesses()
    local db = getDatabase()
    if not db then
        return
    end

    if db.loadBusinesses then
        local stored = db.loadBusinesses() or {}
        for id, cfg in pairs(config.Shops or {}) do
            local state = stored[id] or {}
            state.label = cfg.label
            state.stock = state.stock or {}
            state.ledger = state.ledger or { sales = 0, tax = 0, municipal = 0 }
            state.balance = state.balance or 0
            for item, itemCfg in pairs(cfg.items or {}) do
                if state.stock[item] == nil then
                    state.stock[item] = itemCfg.stock or 0
                end
            end
            Businesses[id] = state
        end
    end
end

local function getItemLabel(itemName)
    ensureCore()
    local inventory = RP and RP.config and RP.config.Inventory and RP.config.Inventory.Items
    local item = inventory and inventory[itemName]
    return item and item.label or itemName
end

local function computeTotals(price, quantity)
    local base = price * quantity
    local tax = round(base * (config.SalesTax or 0))
    local municipal = round(base * (config.MunicipalRate or 0))
    local total = base + tax + municipal
    return base, tax, municipal, total
end

local function restockShop(shopId, manifest)
    ensureCore()

    if type(shopId) ~= 'string' then
        return false, 'commerce_unknown_shop'
    end

    local cfg = config.Shops and config.Shops[shopId]
    if not cfg then
        return false, 'commerce_unknown_shop'
    end

    local state = ensureBusinessState(shopId)
    if not state then
        return false, 'commerce_unknown_shop'
    end

    local summary = {}
    manifest = manifest or {}

    for itemName, amount in pairs(manifest) do
        local quantity = math.floor(tonumber(amount) or 0)
        if quantity > 0 then
            local itemCfg = cfg.items and cfg.items[itemName]
            if itemCfg then
                local previous = state.stock[itemName] or 0
                local maxStock = itemCfg.maxStock or math.max(itemCfg.stock or 0, previous)
                local newStock = math.min(maxStock, previous + quantity)
                state.stock[itemName] = newStock

                table.insert(summary, {
                    item = itemName,
                    label = getItemLabel(itemName),
                    previous = previous,
                    new = newStock,
                    added = newStock - previous
                })
            end
        end
    end

    if #summary == 0 then
        return false, 'commerce_item_missing'
    end

    persistBusiness(shopId)

    return true, {
        shop = cfg.label,
        summary = summary
    }
end

local function purchase(source, shopId, itemName, quantity, method)
    ensureCore()
    local cfg = config.Shops and config.Shops[shopId]
    if not cfg then
        TriggerClientEvent('rp_core:notify', source, _U('commerce_unknown_shop'), 'error')
        return
    end

    local state = ensureBusinessState(shopId)
    if not state then
        TriggerClientEvent('rp_core:notify', source, _U('commerce_unknown_shop'), 'error')
        return
    end

    quantity = math.max(1, math.floor(tonumber(quantity) or 1))
    local itemCfg = cfg.items and cfg.items[itemName]
    if not itemCfg then
        TriggerClientEvent('rp_core:notify', source, _U('commerce_item_missing'), 'error')
        return
    end

    state.stock[itemName] = state.stock[itemName] or itemCfg.stock or 0
    if state.stock[itemName] < quantity then
        TriggerClientEvent('rp_core:notify', source, _U('commerce_insufficient_stock', getItemLabel(itemName)), 'error')
        return
    end

    local base, tax, municipal, total = computeTotals(itemCfg.price, quantity)
    local ok, reason = RP.addMoney(source, -total, method or 'bank', { notify = false })
    if not ok then
        TriggerClientEvent('rp_core:notify', source, reason or _U('commerce_payment_failed'), 'error')
        return
    end

    local success = exports['inventory']:AddItem(source, itemName, quantity, {})
    if not success then
        RP.addMoney(source, total, method or 'bank', { notify = false, allowDebt = true })
        TriggerClientEvent('rp_core:notify', source, _U('commerce_inventory_full'), 'error')
        return
    end

    state.stock[itemName] = state.stock[itemName] - quantity
    state.balance = (state.balance or 0) + base
    state.ledger.sales = (state.ledger.sales or 0) + base
    state.ledger.tax = (state.ledger.tax or 0) + tax
    state.ledger.municipal = (state.ledger.municipal or 0) + municipal

    if RP.adjustLedger then
        if tax > 0 then
            RP.adjustLedger('treasury', tax)
        end
        if municipal > 0 then
            RP.adjustLedger('municipal', municipal)
        end
    end

    persistBusiness(shopId)

    local player = RP.ensurePlayer and RP.ensurePlayer(source)
    local db = getDatabase()
    if db and db.logBusinessTransaction and player then
        db.logBusinessTransaction({
            businessId = shopId,
            identifier = player.identifier,
            citizenId = player.citizenId,
            item = itemName,
            quantity = quantity,
            unitPrice = itemCfg.price,
            total = total,
            payment = method or 'bank'
        })
    end

    TriggerClientEvent('rp_core:notify', source, _U('commerce_purchase_success', quantity, getItemLabel(itemName), cfg.label, formatCurrency(total)), 'success')
end

local function listShops(source)
    if source == 0 then
        print('--- Lojas disponíveis ---')
        for id, cfg in pairs(config.Shops or {}) do
            print(('%s — %s (%s)'):format(id, cfg.label, cfg.type))
        end
        return
    end

    for id, cfg in pairs(config.Shops or {}) do
        TriggerClientEvent('rp_core:notify', source, _U('commerce_listing', id, cfg.label, cfg.type), 'info')
    end

    TriggerClientEvent('rp_core:notify', source, _U('commerce_listing_hint'), 'success')
end

local function showShop(source, shopId)
    local cfg = config.Shops and config.Shops[shopId]
    if not cfg then
        TriggerClientEvent('rp_core:notify', source, _U('commerce_unknown_shop'), 'error')
        return
    end

    ensureBusinessState(shopId)
    local state = Businesses[shopId]
    TriggerClientEvent('rp_core:notify', source, _U('commerce_detail_header', cfg.label, cfg.type), 'info')

    for itemName, itemCfg in pairs(cfg.items or {}) do
        local stock = state.stock[itemName] or 0
        TriggerClientEvent('rp_core:notify', source, _U('commerce_item_line', getItemLabel(itemName), itemCfg.price, stock, itemCfg.maxStock or stock), stock > 0 and 'info' or 'warning')
    end

    TriggerClientEvent('comercio:setWaypoint', source, cfg.location, cfg.label)
end

local function restock(source, shopId, itemName, amount)
    ensureCore()

    local player = RP.ensurePlayer and RP.ensurePlayer(source)
    if not player then
        return
    end

    local isAdmin = RP.isManagement and RP.isManagement(source)
    if not isAdmin and player.job ~= 'camionista' then
        TriggerClientEvent('rp_core:notify', source, _U('commerce_restock_denied'), 'error')
        return
    end

    amount = math.max(1, math.floor(tonumber(amount) or 1))

    local ok, data = restockShop(shopId, { [itemName] = amount })
    if not ok then
        TriggerClientEvent('rp_core:notify', source, _U(data or 'commerce_item_missing'), 'error')
        return
    end

    for _, entry in ipairs(data.summary) do
        TriggerClientEvent('rp_core:notify', source, _U('commerce_restock_success', entry.label or entry.item, entry.new, data.shop), 'success')
    end

    for _, entry in ipairs(data.summary) do
        print(('[COMERCIO] %s: %s'):format(data.shop, _U('commerce_restock_logged', entry.label or entry.item, entry.previous, entry.new)))
    end
end

RegisterNetEvent('comercio:comprar', function(shopId, itemName, quantity, method)
    purchase(source, tostring(shopId), tostring(itemName), quantity, method)
end)

RegisterCommand('lojas', function(source)
    listShops(source)
end, false)

RegisterCommand('loja', function(source, args)
    showShop(source, tostring(args[1] or ''))
end, false)

RegisterCommand('comprar', function(source, args)
    purchase(source, tostring(args[1] or ''), tostring(args[2] or ''), args[3], args[4])
end, false)

RegisterCommand('reporstock', function(source, args)
    restock(source, tostring(args[1] or ''), tostring(args[2] or ''), args[3])
end, false)

RegisterNetEvent('comercio:restock', function(shopId, manifest)
    ensureCore()

    local src = source
    local RP = ensureCore()
    local allowed = false
    if RP then
        if RP.isManagement and RP.isManagement(src) then
            allowed = true
        else
            local player = RP.players and RP.players[src]
            if player and (player.job == 'camionista' or player.job == 'logistica' or player.job == 'logistica_abastecimento') then
                allowed = true
            end
        end
    end

    if not allowed then
        TriggerClientEvent('rp_core:notify', src, _U('commerce_restock_denied'), 'error')
        return
    end

    local ok, data = restockShop(tostring(shopId or ''), manifest)
    if not ok then
        TriggerClientEvent('rp_core:notify', src, _U(data or 'commerce_item_missing'), 'error')
        return
    end

    for _, entry in ipairs(data.summary) do
        TriggerClientEvent('rp_core:notify', src, _U('commerce_restock_success', entry.label or entry.item, entry.new, data.shop), 'success')
    end

    for _, entry in ipairs(data.summary) do
        print(('[COMERCIO] %s: %s'):format(data.shop, _U('commerce_restock_logged', entry.label or entry.item, entry.previous, entry.new)))
    end
end)

AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    ensureCore()
    loadBusinesses()
end)

exports('RestockShop', restockShop)

AddEventHandler('rp_core:databaseReady', function()
    loadBusinesses()
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    for id in pairs(Businesses) do
        persistBusiness(id)
    end
end)

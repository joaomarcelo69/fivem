local Database = {}
local ready = false
local onReadyCallbacks = {}

local function triggerCallbacks()
    ready = true
    for _, cb in ipairs(onReadyCallbacks) do
        pcall(cb)
    end
    onReadyCallbacks = {}
    TriggerEvent('rp_core:databaseReady', Database)
end

local function queryAwait(method, sql, params)
    if not MySQL then
        return nil
    end

    if MySQL[method] and MySQL[method].await then
        return MySQL[method].await(sql, params)
    end

    if not MySQL[method] then
        if method == 'single' then
            local list = queryAwait('query', sql, params)
            if list and list[1] then
                return list[1]
            end
            return nil
        elseif method == 'scalar' then
            local row = queryAwait('single', sql, params)
            if not row then return nil end
            for _, value in pairs(row) do
                return value
            end
            return nil
        end

        return nil
    end

    local p = promise.new()
    MySQL[method](sql, params or {}, function(result)
        p:resolve(result)
    end)
    return Citizen.Await(p)
end

local function exec(sql, params)
    return queryAwait('query', sql, params)
end

local function ensureLedgerRow()
    local row = queryAwait('single', 'SELECT * FROM rp_ledger WHERE id = 1 LIMIT 1', {})
    if not row then
        exec([[INSERT INTO rp_ledger (id, treasury, social_security, unemployment, municipal, bank_reserves)
                VALUES (1, 0, 0, 0, 0, 0)
                ON DUPLICATE KEY UPDATE updated_at = CURRENT_TIMESTAMP]])
    end
end

local function ensurePlayersTable()
    exec([[CREATE TABLE IF NOT EXISTS rp_players (
            identifier VARCHAR(64) NOT NULL,
            slot TINYINT NOT NULL DEFAULT 1,
            citizen_id VARCHAR(16) NOT NULL,
            firstname VARCHAR(64) NULL,
            lastname VARCHAR(64) NULL,
            job VARCHAR(64) NOT NULL DEFAULT 'desempregado',
            money INT NOT NULL DEFAULT 0,
            bank INT NOT NULL DEFAULT 0,
            status LONGTEXT NULL,
            inventory LONGTEXT NULL,
            last_position LONGTEXT NULL,
            created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (identifier, slot),
            INDEX idx_rp_players_identifier (identifier)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;]])

    local hasSlot = queryAwait('scalar', [[SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'rp_players' AND COLUMN_NAME = 'slot']])
    if (tonumber(hasSlot) or 0) == 0 then
        exec('ALTER TABLE rp_players ADD COLUMN slot TINYINT NOT NULL DEFAULT 1 AFTER identifier')
    end

    local hasComposite = queryAwait('scalar', [[SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'rp_players' AND INDEX_NAME = 'PRIMARY' AND COLUMN_NAME = 'slot']])
    if (tonumber(hasComposite) or 0) == 0 then
        exec('ALTER TABLE rp_players DROP PRIMARY KEY, ADD PRIMARY KEY (identifier, slot)')
    end

    local hasIndex = queryAwait('scalar', [[SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'rp_players' AND INDEX_NAME = 'idx_rp_players_identifier']])
    if (tonumber(hasIndex) or 0) == 0 then
        exec('CREATE INDEX idx_rp_players_identifier ON rp_players (identifier)')
    end
end

local function bootstrap()
    ensurePlayersTable()

    exec([[CREATE TABLE IF NOT EXISTS rp_ledger (
            id TINYINT NOT NULL,
            treasury INT NOT NULL DEFAULT 0,
            social_security INT NOT NULL DEFAULT 0,
            unemployment INT NOT NULL DEFAULT 0,
            municipal INT NOT NULL DEFAULT 0,
            bank_reserves INT NOT NULL DEFAULT 0,
            updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (id)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;]])

    exec([[CREATE TABLE IF NOT EXISTS rp_property_ownership (
            property_id VARCHAR(64) NOT NULL,
            identifier VARCHAR(64) NOT NULL,
            citizen_id VARCHAR(16) NULL,
            firstname VARCHAR(64) NULL,
            lastname VARCHAR(64) NULL,
            purchase_price INT NOT NULL,
            tax_due DATE NULL,
            storage LONGTEXT NULL,
            created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (property_id),
            INDEX idx_property_identifier (identifier)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;]])

    exec([[CREATE TABLE IF NOT EXISTS rp_property_payments (
            id INT NOT NULL AUTO_INCREMENT,
            property_id VARCHAR(64) NOT NULL,
            identifier VARCHAR(64) NOT NULL,
            amount INT NOT NULL,
            paid_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (id)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;]])

    exec([[CREATE TABLE IF NOT EXISTS rp_businesses (
            business_id VARCHAR(64) NOT NULL,
            label VARCHAR(128) NULL,
            balance INT NOT NULL DEFAULT 0,
            stock LONGTEXT NULL,
            ledger LONGTEXT NULL,
            updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (business_id)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;]])

    exec([[CREATE TABLE IF NOT EXISTS rp_business_transactions (
            id INT NOT NULL AUTO_INCREMENT,
            business_id VARCHAR(64) NOT NULL,
            identifier VARCHAR(64) NULL,
            citizen_id VARCHAR(16) NULL,
            item VARCHAR(64) NOT NULL,
            quantity INT NOT NULL,
            unit_price INT NOT NULL,
            total INT NOT NULL,
            payment_method VARCHAR(16) NOT NULL,
            created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (id),
            INDEX idx_business (business_id)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;]])

    ensureLedgerRow()
end

local function waitForReady()
    if ready then return end
    local co = coroutine.running()
    Database.onReady(function()
        if co then
            local success, err = coroutine.resume(co)
            if not success then
                print(('^1[RP Database]^7 erro ao retomar coroutine: %s'):format(err))
            end
        end
    end)
    coroutine.yield()
end

function Database.onReady(cb)
    if ready then
        cb()
        return
    end

    table.insert(onReadyCallbacks, cb)
end

function Database.isReady()
    return ready
end

function Database.fetchPlayer(identifier, slot)
    waitForReady()
    slot = slot or 1
    local row = queryAwait('single', 'SELECT * FROM rp_players WHERE identifier = ? AND slot = ? LIMIT 1', { identifier, slot })
    if not row then
        return nil
    end

    row.slot = row.slot or slot
    if row.status then
        row.status = json.decode(row.status) or {}
    else
        row.status = {}
    end

    if row.inventory then
        row.inventory = json.decode(row.inventory) or {}
    else
        row.inventory = {}
    end

    return row
end

function Database.fetchPlayerSlots(identifier)
    waitForReady()
    local rows = queryAwait('query', 'SELECT slot, citizen_id, firstname, lastname, job FROM rp_players WHERE identifier = ? ORDER BY slot', { identifier }) or {}
    return rows
end

function Database.savePlayer(player)
    if not player or not player.identifier then
        return
    end

    waitForReady()
    local statusJson = json.encode(player.status or {})
    local inventoryJson = json.encode(player.inventory or {})

    exec([[INSERT INTO rp_players (identifier, slot, citizen_id, firstname, lastname, job, money, bank, status, inventory)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE
                citizen_id = VALUES(citizen_id),
                firstname = VALUES(firstname),
                lastname = VALUES(lastname),
                job = VALUES(job),
                money = VALUES(money),
                bank = VALUES(bank),
                status = VALUES(status),
                inventory = VALUES(inventory),
                updated_at = CURRENT_TIMESTAMP
        ]], {
        player.identifier,
        player.slot or 1,
        player.citizenId or player.citizen_id or 'PT-000000',
        player.firstname,
        player.lastname,
        player.job,
        math.floor(player.money or 0),
        math.floor(player.bank or 0),
        statusJson,
        inventoryJson
    })
end

function Database.saveInventory(identifier, slot, inventory)
    if not identifier then return end
    slot = slot or 1
    waitForReady()
    exec('UPDATE rp_players SET inventory = ?, updated_at = CURRENT_TIMESTAMP WHERE identifier = ? AND slot = ?', { json.encode(inventory or {}), identifier, slot })
end

function Database.saveStatus(identifier, slot, status)
    if not identifier then return end
    slot = slot or 1
    waitForReady()
    exec('UPDATE rp_players SET status = ?, updated_at = CURRENT_TIMESTAMP WHERE identifier = ? AND slot = ?', { json.encode(status or {}), identifier, slot })
end

function Database.loadLedger()
    waitForReady()
    local row = queryAwait('single', 'SELECT * FROM rp_ledger WHERE id = 1 LIMIT 1', {})
    if not row then
        ensureLedgerRow()
        row = queryAwait('single', 'SELECT * FROM rp_ledger WHERE id = 1 LIMIT 1', {})
    end

    return {
        treasury = row and row.treasury or 0,
        socialSecurity = row and row.social_security or 0,
        unemployment = row and row.unemployment or 0,
        municipal = row and row.municipal or 0,
        bankReserves = row and row.bank_reserves or 0
    }
end

function Database.saveLedger(ledger)
    if not ledger then return end
    waitForReady()
    exec([[INSERT INTO rp_ledger (id, treasury, social_security, unemployment, municipal, bank_reserves)
            VALUES (1, ?, ?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE
                treasury = VALUES(treasury),
                social_security = VALUES(social_security),
                unemployment = VALUES(unemployment),
                municipal = VALUES(municipal),
                bank_reserves = VALUES(bank_reserves),
                updated_at = CURRENT_TIMESTAMP
        ]], {
        math.floor(ledger.treasury or 0),
        math.floor(ledger.socialSecurity or 0),
        math.floor(ledger.unemploymentFund or ledger.unemployment or 0),
        math.floor(ledger.municipal or 0),
        math.floor(ledger.bankReserves or 0)
    })
end

function Database.loadPropertyOwnership()
    waitForReady()
    local rows = queryAwait('query', 'SELECT * FROM rp_property_ownership', {}) or {}
    local ownership = {}

    for _, row in ipairs(rows) do
        ownership[row.property_id] = {
            identifier = row.identifier,
            citizenId = row.citizen_id,
            firstname = row.firstname,
            lastname = row.lastname,
            purchasePrice = row.purchase_price,
            taxDue = row.tax_due,
            storage = row.storage and json.decode(row.storage) or {}
        }
    end

    return ownership
end

function Database.setPropertyOwnership(propertyId, data)
    waitForReady()
    exec([[INSERT INTO rp_property_ownership (property_id, identifier, citizen_id, firstname, lastname, purchase_price, tax_due, storage)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE
                identifier = VALUES(identifier),
                citizen_id = VALUES(citizen_id),
                firstname = VALUES(firstname),
                lastname = VALUES(lastname),
                purchase_price = VALUES(purchase_price),
                tax_due = VALUES(tax_due),
                storage = VALUES(storage),
                updated_at = CURRENT_TIMESTAMP
        ]], {
        propertyId,
        data.identifier,
        data.citizenId,
        data.firstname,
        data.lastname,
        math.floor(data.purchasePrice or 0),
        data.taxDue,
        json.encode(data.storage or {})
    })
end

function Database.clearProperty(propertyId)
    waitForReady()
    exec('DELETE FROM rp_property_ownership WHERE property_id = ?', { propertyId })
end

function Database.logPropertyPayment(propertyId, identifier, amount)
    waitForReady()
    exec('INSERT INTO rp_property_payments (property_id, identifier, amount) VALUES (?, ?, ?)', {
        propertyId,
        identifier,
        math.floor(amount or 0)
    })
end

function Database.savePropertyStorage(propertyId, storage)
    waitForReady()
    exec('UPDATE rp_property_ownership SET storage = ?, updated_at = CURRENT_TIMESTAMP WHERE property_id = ?', {
        json.encode(storage or {}),
        propertyId
    })
end

function Database.loadBusinesses()
    waitForReady()
    local rows = queryAwait('query', 'SELECT * FROM rp_businesses', {}) or {}
    local businesses = {}

    for _, row in ipairs(rows) do
        businesses[row.business_id] = {
            label = row.label,
            balance = row.balance or 0,
            stock = row.stock and json.decode(row.stock) or {},
            ledger = row.ledger and json.decode(row.ledger) or {}
        }
    end

    return businesses
end

function Database.saveBusiness(businessId, info)
    waitForReady()
    exec([[INSERT INTO rp_businesses (business_id, label, balance, stock, ledger)
            VALUES (?, ?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE
                label = VALUES(label),
                balance = VALUES(balance),
                stock = VALUES(stock),
                ledger = VALUES(ledger),
                updated_at = CURRENT_TIMESTAMP
        ]], {
        businessId,
        info.label,
        math.floor(info.balance or 0),
        json.encode(info.stock or {}),
        json.encode(info.ledger or {})
    })
end

function Database.logBusinessTransaction(entry)
    waitForReady()
    exec([[INSERT INTO rp_business_transactions (business_id, identifier, citizen_id, item, quantity, unit_price, total, payment_method)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        ]], {
        entry.businessId,
        entry.identifier,
        entry.citizenId,
        entry.item,
        entry.quantity,
        math.floor(entry.unitPrice or 0),
        math.floor(entry.total or 0),
        entry.payment or 'banco'
    })
end

local function start()
    if ready then return end
    bootstrap()
    triggerCallbacks()
end

if MySQL and MySQL.ready then
    MySQL.ready(start)
else
    CreateThread(function()
        while not MySQL do
            Wait(200)
        end

        if MySQL.ready then
            MySQL.ready(start)
        else
            start()
        end
    end)
end

_G.RP_DATABASE = Database
return Database

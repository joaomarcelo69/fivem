local RP = {}
RP.players = {}
RP.characters = {}
RP.activeSlots = {}
RP.ledger = {
    treasury = 0,
    socialSecurity = 0,
    unemploymentFund = 0,
    municipal = 0,
    bankReserves = 0
}

local Database = nil
local ledgerDirty = false
local characterSwitchCooldown = {}

local function ensureDatabase()
    if not Database then
        Database = _G.RP_DATABASE
        if Database then
            RP.database = Database
        end
    end

    return Database
end

local function loadLedgerFromDatabase()
    local db = ensureDatabase()
    if not db or not db.loadLedger then
        return
    end

    local stored = db.loadLedger()
    if not stored then
        return
    end

    RP.ledger.treasury = stored.treasury or 0
    RP.ledger.socialSecurity = stored.socialSecurity or stored.social_security or 0
    RP.ledger.unemploymentFund = stored.unemploymentFund or stored.unemployment or 0
    RP.ledger.municipal = stored.municipal or 0
    RP.ledger.bankReserves = stored.bankReserves or 0
end

local function markLedgerDirty()
    ledgerDirty = true
end

local function getIdentifier(source)
    local identifier = GetPlayerIdentifierByType(source, 'license')
    if identifier and identifier ~= '' then
        return identifier
    end

    local count = GetNumPlayerIdentifiers(source)
    for i = 0, count - 1 do
        local id = GetPlayerIdentifier(source, i)
        if id and id ~= '' then
            return id
        end
    end

    return ('temporary:%s'):format(source)
end

local function generateCitizenId(identifier, slot)
    local hash = math.abs(GetHashKey(('%s:%s'):format(identifier, slot or 1)))
    return ('PT-%06d'):format(hash % 1000000)
end

local function seedStatus()
    return {
        hunger = RPConfig.Status.hunger.start,
        thirst = RPConfig.Status.thirst.start,
        stress = RPConfig.Status.stress.start
    }
end

local function newInventoryTemplate()
    return {
        slots = {},
        usedSlots = 0,
        weight = 0,
        maxSlots = (RPConfig.Inventory and RPConfig.Inventory.baseSlots) or 24,
        maxWeight = (RPConfig.Inventory and RPConfig.Inventory.maxWeight) or 50.0
    }
end

local function hydrateInventory(data)
    local template = newInventoryTemplate()
    if type(data) ~= 'table' then
        return template
    end

    data.slots = data.slots or {}
    data.usedSlots = data.usedSlots or 0
    data.weight = data.weight or 0
    data.maxSlots = data.maxSlots or template.maxSlots
    data.maxWeight = data.maxWeight or template.maxWeight

    return data
end

local function loadCharacter(identifier, slot, createIfMissing)
    slot = slot or 1
    local db = ensureDatabase()
    local stored = nil

    if db and db.fetchPlayer then
        stored = db.fetchPlayer(identifier, slot)
    end

    if not stored and not createIfMissing then
        return nil, false
    end

    local player = {
        source = nil,
        identifier = identifier,
        slot = slot,
        citizenId = generateCitizenId(identifier, slot),
        firstname = nil,
        lastname = nil,
        job = 'desempregado',
        money = RPConfig.StartingMoney,
        bank = RPConfig.StartingBank,
        status = seedStatus(),
        inventory = newInventoryTemplate()
    }

    local isReturning = false

    if stored then
        isReturning = true
        player.citizenId = stored.citizen_id or stored.citizenId or player.citizenId
        player.firstname = stored.firstname
        player.lastname = stored.lastname
        player.job = stored.job or player.job
        player.money = stored.money or player.money
        player.bank = stored.bank or player.bank
        if stored.status and next(stored.status) then
            player.status = stored.status
        end
        player.inventory = hydrateInventory(stored.inventory)
    elseif createIfMissing then
        if db and db.savePlayer then
            db.savePlayer(player)
        end
    else
        return nil, false
    end

    return player, isReturning
end

local function syncPlayerToClient(source, player)
    TriggerClientEvent('rp_core:initPlayer', source, player)
    TriggerClientEvent('rp_core:statusSync', source, player.status)
    TriggerClientEvent('rp_core:moneySync', source, player.money, player.bank)
end

local function isManagement(source)
    if source == 0 then
        return true
    end

    if not RPConfig.Permissions or not RPConfig.Permissions.managementGroups then
        return false
    end

    for _, group in ipairs(RPConfig.Permissions.managementGroups) do
        if IsPlayerAceAllowed(source, group) then
            return true
        end
    end

    return false
end

local function ensurePlayer(source)
    local existing = RP.players[source]
    if existing then
        existing.source = source
        return existing
    end

    local identifier = getIdentifier(source)
    if not identifier then
        return nil
    end

    local characterConfig = RPConfig.Characters or {}
    local activeSlot = RP.activeSlots[identifier] or characterConfig.defaultSlot or 1
    RP.activeSlots[identifier] = activeSlot

    local player, isReturning = loadCharacter(identifier, activeSlot, true)
    if not player then
        return nil
    end

    player.source = source

    RP.players[source] = player
    RP.characters[identifier] = RP.characters[identifier] or {}
    RP.characters[identifier][activeSlot] = player

    syncPlayerToClient(source, player)

    if not player.firstname then
        TriggerClientEvent('rp_core:notify', source, _U('identity_prompt'), 'info')
    end

    if not isReturning then
        TriggerEvent('rp_core:playerCreated', source, player)
    end

    TriggerEvent('rp_core:playerLoaded', source, player, isReturning)
    TriggerEvent('rp_core:playerJobUpdated', source, nil, player.job, RPConfig.Jobs[player.job])

    return player
end

local function setStatus(source, status)
    local player = ensurePlayer(source)
    player.status = status
    TriggerClientEvent('rp_core:statusSync', source, status)

    local db = ensureDatabase()
    if db and db.saveStatus then
        db.saveStatus(player.identifier, player.slot, status)
    end
end

local function setJob(source, jobName)
    local job = RPConfig.Jobs[jobName]
    if not job then
        return false, _U('job_not_found', jobName)
    end

    local player = ensurePlayer(source)
    local previousJob = player.job
    local previousData = RPConfig.Jobs[previousJob]

    player.job = jobName
    TriggerClientEvent('rp_core:notify', source, _U('job_set', job.label), 'success')
    TriggerClientEvent('rp_core:jobAssigned', source, jobName, job)
    TriggerEvent('rp_core:playerJobUpdated', source, previousJob, jobName, job, previousData)
    local db = ensureDatabase()
    if db and db.savePlayer then
        db.savePlayer(player)
    end

    return true
end

local function addMoney(source, amount, account, opts)
    if type(account) == 'table' and opts == nil then
        opts = account
        account = nil
    end

    opts = opts or {}
    amount = math.floor(tonumber(amount) or 0)
    local player = ensurePlayer(source)
    account = account or 'money'

    local notify = opts.notify
    if notify == nil then
        notify = true
    end

    local currentBalance = account == 'bank' and player.bank or player.money
    local newBalance = currentBalance + amount

    if amount < 0 and newBalance < 0 and not opts.allowDebt then
        if notify then
            local messageKey = account == 'bank' and 'bank_insufficient' or 'wallet_insufficient'
            TriggerClientEvent('rp_core:notify', source, _U(messageKey), 'error')
        end
        return false, account == 'bank' and _U('bank_insufficient') or _U('wallet_insufficient')
    end

    if amount ~= 0 then
        if account == 'bank' then
            player.bank = newBalance
        else
            player.money = newBalance
        end
    end

    TriggerClientEvent('rp_core:moneySync', source, player.money, player.bank)

    if notify and amount ~= 0 then
        local messageKey = amount >= 0 and 'money_added' or 'money_removed'
        TriggerClientEvent('rp_core:notify', source, _U(messageKey, math.abs(amount)), amount >= 0 and 'success' or 'error')
    end

    if opts.message then
        TriggerClientEvent('rp_core:notify', source, opts.message, opts.messageType or 'info')
    end

    local db = ensureDatabase()
    if db and db.savePlayer then
        db.savePlayer(player)
    end

    return true
end

local function getPlayersByJob(jobName)
    local list = {}
    for src, data in pairs(RP.players) do
        if data.job == jobName then
            table.insert(list, src)
        end
    end
    return list
end

local function sortedJobList()
    local jobs = {}
    for name, job in pairs(RPConfig.Jobs or {}) do
        table.insert(jobs, { name = name, label = job.label or name })
    end

    table.sort(jobs, function(a, b)
        return a.label < b.label
    end)

    return jobs
end

local function loadCharacterSlots(identifier)
    local db = ensureDatabase()
    local slots = {}

    if db and db.fetchPlayerSlots then
        local rows = db.fetchPlayerSlots(identifier) or {}
        for _, row in ipairs(rows) do
            local slotIndex = tonumber(row.slot) or row.slot
            if slotIndex then
                row.slot = slotIndex
                slots[slotIndex] = row
            end
        end
    end

    return slots
end

local function countEntries(map)
    local count = 0
    for _, _ in pairs(map) do
        count = count + 1
    end
    return count
end

local function notifyCharactersList(source)
    if source == 0 then
        return
    end

    local identifier = getIdentifier(source)
    if not identifier then
        return
    end

    local config = RPConfig.Characters or {}
    local maxSlots = config.maxSlots or 3
    local slotData = loadCharacterSlots(identifier)
    local used = countEntries(slotData)
    local activeSlot = RP.activeSlots[identifier] or 1

    TriggerClientEvent('rp_core:notify', source, _U('characters_header', used, maxSlots), 'info')

    for slot = 1, maxSlots do
        local row = slotData[slot]
        local messageType = 'info'
        local entry

        if row then
            local jobLabel = (row.job and RPConfig.Jobs[row.job] and RPConfig.Jobs[row.job].label) or row.job or 'Desempregado'
            local firstname = row.firstname or ''
            local lastname = row.lastname or ''
            local fullname = (firstname .. ' ' .. lastname):gsub('^%s+', ''):gsub('%s+$', '')
            if fullname == '' then
                fullname = _U('characters_placeholder_name')
            end
            entry = _U('characters_entry', slot, fullname, jobLabel or 'Desempregado')
        else
            entry = _U('characters_empty_slot', slot)
            messageType = 'warning'
        end

        if slot == activeSlot then
            entry = entry .. ' ★'
        end

        TriggerClientEvent('rp_core:notify', source, entry, messageType)
    end

    TriggerClientEvent('rp_core:notify', source, _U('characters_hint', maxSlots), 'success')
end

local function createNewCharacter(source, firstname, lastname)
    local identifier = getIdentifier(source)
    if not identifier then
        return
    end

    local config = RPConfig.Characters or {}
    local maxSlots = config.maxSlots or 3
    local slotData = loadCharacterSlots(identifier)

    local occupied = countEntries(slotData)
    if occupied >= maxSlots then
        TriggerClientEvent('rp_core:notify', source, _U('characters_limit_reached', maxSlots), 'error')
        return
    end

    local targetSlot
    for slot = 1, maxSlots do
        if not slotData[slot] then
            targetSlot = slot
            break
        end
    end

    if not targetSlot then
        TriggerClientEvent('rp_core:notify', source, _U('characters_limit_reached', maxSlots), 'error')
        return
    end

    local character, existed = loadCharacter(identifier, targetSlot, true)
    if not character then
        TriggerClientEvent('rp_core:notify', source, _U('characters_creation_failed'), 'error')
        return
    end

    if existed then
        TriggerClientEvent('rp_core:notify', source, _U('characters_slot_occupied', targetSlot), 'error')
        return
    end

    character.firstname = firstname
    character.lastname = lastname
    character.job = 'desempregado'
    character.money = RPConfig.StartingMoney
    character.bank = RPConfig.StartingBank
    character.status = seedStatus()
    character.inventory = newInventoryTemplate()

    RP.characters[identifier] = RP.characters[identifier] or {}
    RP.characters[identifier][targetSlot] = character

    local db = ensureDatabase()
    if db and db.savePlayer then
        db.savePlayer(character)
    end

    TriggerClientEvent('rp_core:notify', source, _U('characters_create_success', firstname, lastname, targetSlot), 'success')
    notifyCharactersList(source)
end

local function switchCharacterSlot(source, requestedSlot)
    local identifier = getIdentifier(source)
    if not identifier then
        return
    end

    local config = RPConfig.Characters or {}
    local maxSlots = config.maxSlots or 3
    local targetSlot = tonumber(requestedSlot or 0) or 0

    if targetSlot < 1 or targetSlot > maxSlots then
        TriggerClientEvent('rp_core:notify', source, _U('characters_invalid_slot', maxSlots), 'error')
        return
    end

    local activeSlot = RP.activeSlots[identifier] or 1
    if targetSlot == activeSlot then
        TriggerClientEvent('rp_core:notify', source, _U('characters_already_active', targetSlot), 'info')
        return
    end

    local cooldown = config.switchCooldown or 30
    local now = os.time()
    local last = characterSwitchCooldown[identifier]
    if last and (now - last) < cooldown then
        local remaining = cooldown - (now - last)
        TriggerClientEvent('rp_core:notify', source, _U('characters_switch_cooldown', remaining), 'warning')
        return
    end

    local character, existed = loadCharacter(identifier, targetSlot, false)
    if not character or not existed then
        TriggerClientEvent('rp_core:notify', source, _U('characters_switch_missing', targetSlot), 'error')
        return
    end

    RP.characters[identifier] = RP.characters[identifier] or {}
    RP.characters[identifier][targetSlot] = character

    local previous = RP.players[source]
    local previousJob = previous and previous.job or nil
    local previousJobData = previousJob and RPConfig.Jobs[previousJob] or nil

    if previous then
        local db = ensureDatabase()
        if db and db.savePlayer then
            db.savePlayer(previous)
        end
        previous.source = nil
    end

    RP.activeSlots[identifier] = targetSlot
    character.source = source
    RP.players[source] = character

    syncPlayerToClient(source, character)

    TriggerEvent('rp_core:playerLoaded', source, character, true)
    TriggerEvent('rp_core:playerJobUpdated', source, previousJob, character.job, RPConfig.Jobs[character.job], previousJobData)

    TriggerClientEvent('rp_core:notify', source, _U('characters_switch_success', targetSlot), 'success')
    characterSwitchCooldown[identifier] = now
    notifyCharactersList(source)
end

local function adjustLedger(account, amount)
    if not account or amount == 0 then
        return
    end

    if not RP.ledger[account] then
        RP.ledger[account] = 0
    end

    RP.ledger[account] = RP.ledger[account] + amount
    markLedgerDirty()

    local db = ensureDatabase()
    if db and db.saveLedger then
        db.saveLedger(RP.ledger)
        ledgerDirty = false
    end

    return RP.ledger[account]
end

local function roundLedgerValue(value)
    value = value or 0
    if value >= 0 then
        return math.floor(value + 0.5)
    else
        return -math.floor(math.abs(value) + 0.5)
    end
end

AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    ensureDatabase()
    loadLedgerFromDatabase()
end)

AddEventHandler('rp_core:databaseReady', function(db)
    Database = db
    RP.database = db
    loadLedgerFromDatabase()
end)

CreateThread(function()
    while true do
        Wait(300000)

        local db = ensureDatabase()
        if db and db.savePlayer then
            for _, player in pairs(RP.players) do
                db.savePlayer(player)
            end
        end

        if ledgerDirty and db and db.saveLedger then
            ledgerDirty = false
            db.saveLedger(RP.ledger)
        end
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    local db = ensureDatabase()
    if db and db.savePlayer then
        for _, player in pairs(RP.players) do
            db.savePlayer(player)
        end
    end

    if db and db.saveLedger then
        db.saveLedger(RP.ledger)
    end
end)

AddEventHandler('playerJoining', function(oldId)
    local src = tonumber(source) or tonumber(oldId)
    if not src then
        return
    end

    local player = ensurePlayer(src)
    local projectName = GetConvar('sv_projectName', 'Lusitânia RP')
    local playerName = GetPlayerName(src) or 'Cidadão'

    TriggerClientEvent('rp_core:notify', src, _U('player_join', projectName, playerName), 'info')
    if not player.firstname then
        TriggerClientEvent('rp_core:notify', src, _U('identity_prompt'), 'warning')
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    local player = RP.players[src]
    if player then
        local db = ensureDatabase()
        if db and db.savePlayer then
            db.savePlayer(player)
        end
        if player.identifier then
            characterSwitchCooldown[player.identifier] = nil
            if RP.characters[player.identifier] and RP.characters[player.identifier][player.slot] then
                RP.characters[player.identifier][player.slot].source = nil
            end
        end
    end
    RP.players[src] = nil
end)

RegisterNetEvent('rp_core:requestData', function()
    local src = source
    local data = ensurePlayer(src)
    TriggerClientEvent('rp_core:initPlayer', src, data)
end)

RegisterCommand('personagens', function(source)
    if source == 0 then
        print('Use este comando dentro do jogo para consultar os slots de personagem.')
        return
    end

    ensurePlayer(source)
    notifyCharactersList(source)
end, false)

RegisterCommand('novopersonagem', function(source, args)
    if source == 0 then
        print('Comando exclusivo para jogadores.')
        return
    end

    if #args < 2 then
        TriggerClientEvent('rp_core:notify', source, _U('characters_name_required'), 'error')
        return
    end

    local firstname = args[1]
    local lastname = table.concat(args, ' ', 2)
    createNewCharacter(source, firstname, lastname)
end, false)

RegisterCommand('usarpersonagem', function(source, args)
    if source == 0 then
        print('Comando exclusivo para jogadores.')
        return
    end

    if not args[1] then
        TriggerClientEvent('rp_core:notify', source, _U('characters_usage'), 'error')
        return
    end

    switchCharacterSlot(source, args[1])
end, false)

RegisterCommand('identidade', function(source, args)
    local player = ensurePlayer(source)
    if player.firstname then
        TriggerClientEvent('rp_core:notify', source, _U('identity_already_set', player.firstname, player.lastname), 'info')
        return
    end

    if #args < 2 then
        TriggerClientEvent('rp_core:notify', source, _U('identity_usage'), 'error')
        return
    end

    local firstname = args[1]
    local lastname = table.concat(args, ' ', 2)

    player.firstname = firstname
    player.lastname = lastname

    TriggerClientEvent('rp_core:notify', source, _U('identity_success', firstname, lastname, GetConvar('sv_projectName', 'Lusitânia RP')), 'success')
    TriggerClientEvent('rp_core:showIdentity', source, player)
    local db = ensureDatabase()
    if db and db.savePlayer then
        db.savePlayer(player)
    end
    TriggerEvent('rp_core:playerIdentityRegistered', source, player)
end, false)

RegisterCommand('documentos', function(source)
    local player = ensurePlayer(source)
    if not player.firstname then
        TriggerClientEvent('rp_core:notify', source, _U('identity_missing'), 'error')
        return
    end

    local job = RPConfig.Jobs[player.job]
    TriggerClientEvent('rp_core:notify', source, _U('show_documents', player.firstname, player.lastname, player.citizenId, job and job.label or player.job), 'info')
    TriggerClientEvent('rp_core:showIdentity', source, player)
end, false)

RegisterCommand('empregos', function(source)
    local jobs = sortedJobList()

    if source == 0 then
        print(_U('job_list_header'))
        for _, job in ipairs(jobs) do
            print(_U('job_list_entry', job.name, job.label))
        end
        return
    end

    TriggerClientEvent('rp_core:notify', source, _U('job_list_header'), 'info')

    local buffer = {}
    local perLine = 4

    for _, job in ipairs(jobs) do
        table.insert(buffer, _U('job_list_entry', job.name, job.label))

        if #buffer == perLine then
            TriggerClientEvent('rp_core:notify', source, table.concat(buffer, '  |  '), 'info')
            buffer = {}
        end
    end

    if #buffer > 0 then
        TriggerClientEvent('rp_core:notify', source, table.concat(buffer, '  |  '), 'info')
    end

    TriggerClientEvent('rp_core:notify', source, _U('job_list_hint'), 'success')
end, false)

RegisterCommand('dartrabalho', function(source, args)
    if not isManagement(source) then
        TriggerClientEvent('rp_core:notify', source, _U('job_restricted'), 'error')
        return
    end

    local target = tonumber(args[1] or '')
    local jobName = args[2]

    if not target or not jobName then
        TriggerClientEvent('rp_core:notify', source, 'Uso: /dartrabalho <id> <job>', 'error')
        return
    end

    if not RP.players[target] then
        TriggerClientEvent('rp_core:notify', source, 'Jogador offline ou inválido.', 'error')
        return
    end

    local success, message = setJob(target, jobName)
    if not success then
        TriggerClientEvent('rp_core:notify', source, message, 'error')
        return
    end

    TriggerClientEvent('rp_core:notify', source, _U('job_granted_admin', RPConfig.Jobs[jobName].label), 'success')
end, false)

RegisterCommand('relaxar', function(source)
    local player = ensurePlayer(source)
    player.status.stress = math.max(0, (player.status.stress or 0) - 15)
    TriggerClientEvent('rp_core:notify', source, _U('relax_success', math.floor(player.status.stress or 0)), 'success')
    TriggerClientEvent('rp_core:statusSync', source, player.status)
end, false)

RegisterCommand('tesouraria', function(source)
    if not isManagement(source) then
        TriggerClientEvent('rp_core:notify', source, _U('admin_only'), 'error')
        return
    end

    local projectName = GetConvar('sv_projectName', 'Lusitânia RP')
    TriggerClientEvent('rp_core:notify', source, _U('ledger_header', projectName), 'info')

    local ledger = RP.ledger
    TriggerClientEvent(
        'rp_core:notify',
        source,
        _U(
            'ledger_line',
            roundLedgerValue(ledger.treasury),
            roundLedgerValue(ledger.socialSecurity),
            roundLedgerValue(ledger.unemploymentFund),
            roundLedgerValue(ledger.municipal),
            roundLedgerValue(ledger.bankReserves)
        ),
        'info'
    )
end, false)

local function ensureManagement(source)
    if isManagement(source) then
        return true
    end

    if source ~= 0 then
        TriggerClientEvent('rp_core:notify', source, _U('admin_only'), 'error')
    else
        print('[rp_core] ' .. _U('admin_console_only'))
    end

    return false
end

local function resolvePlayer(target)
    target = tonumber(target or '')
    if not target or not RP.players[target] then
        return nil
    end
    return target
end

local function resetStatuses(target)
    local player = ensurePlayer(target)
    if not player or not player.status then
        return
    end

    for statusName, statusConfig in pairs(RPConfig.Status or {}) do
        player.status[statusName] = statusConfig.start or 50
    end

    TriggerClientEvent('rp_core:statusSync', target, player.status)
end

RegisterCommand('adm_tp', function(source, args)
    if source == 0 then
        print('[rp_core] ' .. _U('admin_tp_console'))
        return
    end

    if not ensureManagement(source) then
        return
    end

    local target = resolvePlayer(args[1])
    if not target then
        TriggerClientEvent('rp_core:notify', source, _U('admin_target_missing'), 'error')
        return
    end

    local targetPed = GetPlayerPed(target)
    if targetPed == 0 then
        TriggerClientEvent('rp_core:notify', source, _U('admin_target_missing'), 'error')
        return
    end

    local coords = GetEntityCoords(targetPed)
    TriggerClientEvent('rp_core:adminTeleport', source, coords.x, coords.y, coords.z + 1.0)
    TriggerClientEvent('rp_core:notify', source, _U('admin_tp_self', GetPlayerName(target) or target), 'success')
end, false)

RegisterCommand('adm_trazer', function(source, args)
    if source == 0 then
        print('[rp_core] ' .. _U('admin_tp_console'))
        return
    end

    if not ensureManagement(source) then
        return
    end

    local target = resolvePlayer(args[1])
    if not target then
        TriggerClientEvent('rp_core:notify', source, _U('admin_target_missing'), 'error')
        return
    end

    local adminPed = GetPlayerPed(source)
    if adminPed == 0 then
        TriggerClientEvent('rp_core:notify', source, _U('admin_self_not_ready'), 'error')
        return
    end

    local coords = GetEntityCoords(adminPed)
    TriggerClientEvent('rp_core:adminTeleport', target, coords.x, coords.y, coords.z + 1.0)
    TriggerClientEvent('rp_core:notify', source, _U('admin_bring_success', GetPlayerName(target) or target), 'success')
    TriggerClientEvent('rp_core:notify', target, _U('admin_bring_target', GetPlayerName(source) or _U('admin_staff')), 'warning')
end, false)

RegisterCommand('adm_reanimar', function(source, args)
    if not ensureManagement(source) then
        return
    end

    local target = resolvePlayer(args[1])
    if not target then
        if source ~= 0 then
            TriggerClientEvent('rp_core:notify', source, _U('admin_target_missing'), 'error')
        else
            print('[rp_core] ' .. _U('admin_target_console_missing'))
        end
        return
    end

    local targetPed = GetPlayerPed(target)
    if targetPed == 0 then
        TriggerClientEvent('rp_core:notify', source, _U('admin_target_missing'), 'error')
        return
    end

    resetStatuses(target)
    TriggerClientEvent('rp_core:adminHeal', target)

    if source ~= 0 then
        TriggerClientEvent('rp_core:notify', source, _U('admin_revive_done', GetPlayerName(target) or target), 'success')
    else
        print('[rp_core] ' .. _U('admin_revive_console', GetPlayerName(target) or target))
    end

    TriggerClientEvent('rp_core:notify', target, _U('admin_revive_received'), 'info')
end, false)

RegisterCommand('adm_anuncio', function(source, args)
    if not ensureManagement(source) then
        return
    end

    local message = table.concat(args, ' ')
    if message == nil or message == '' then
        if source == 0 then
            print('[rp_core] ' .. _U('admin_announce_usage'))
        else
            TriggerClientEvent('rp_core:notify', source, _U('admin_announce_usage'), 'error')
        end
        return
    end

    local author = source == 0 and _U('admin_staff') or (GetPlayerName(source) or _U('admin_staff'))
    TriggerClientEvent('rp_core:adminAnnouncement', -1, author, message)
end, false)

RegisterCommand('adm_expulsar', function(source, args)
    if not ensureManagement(source) then
        return
    end

    local target = resolvePlayer(args[1])
    if not target then
        if source == 0 then
            print('[rp_core] ' .. _U('admin_target_console_missing'))
        else
            TriggerClientEvent('rp_core:notify', source, _U('admin_target_missing'), 'error')
        end
        return
    end

    local reason = table.concat(args, ' ', 2)
    if reason == nil or reason == '' then
        reason = _U('admin_default_reason')
    end

    local actor = source == 0 and _U('admin_staff') or (GetPlayerName(source) or _U('admin_staff'))
    DropPlayer(target, _U('admin_kick_reason', actor, reason))

    if source == 0 then
        print('[rp_core] ' .. _U('admin_kick_console', GetPlayerName(target) or target, reason))
    else
        TriggerClientEvent('rp_core:notify', source, _U('admin_kick_success', GetPlayerName(target) or target, reason), 'warning')
    end
end, false)

local accountLabels = {
    money = 'admin_account_wallet',
    bank = 'admin_account_bank'
}

RegisterCommand('adm_dinheiro', function(source, args)
    if not ensureManagement(source) then
        return
    end

    local target = resolvePlayer(args[1])
    local amount = tonumber(args[2] or '')
    local account = args[3] or 'money'

    if not target or not amount or amount == 0 then
        if source == 0 then
            print('[rp_core] ' .. _U('admin_money_usage'))
        else
            TriggerClientEvent('rp_core:notify', source, _U('admin_money_usage'), 'error')
        end
        return
    end

    if not accountLabels[account] then
        if source == 0 then
            print('[rp_core] ' .. _U('admin_account_invalid'))
        else
            TriggerClientEvent('rp_core:notify', source, _U('admin_account_invalid'), 'error')
        end
        return
    end

    local success, message = addMoney(target, amount, account, { notify = false, allowDebt = true })
    if not success then
        if source == 0 then
            print('[rp_core] ' .. message)
        else
            TriggerClientEvent('rp_core:notify', source, message, 'error')
        end
        return
    end

    local label = _U(accountLabels[account])
    local targetName = GetPlayerName(target) or tostring(target)
    local actor = source == 0 and _U('admin_staff') or (GetPlayerName(source) or _U('admin_staff'))

    if amount >= 0 then
        TriggerClientEvent('rp_core:notify', source, _U('admin_money_granted', targetName, amount, label), 'success')
        TriggerClientEvent('rp_core:notify', target, _U('admin_money_received', amount, label, actor), 'success')
    else
        TriggerClientEvent('rp_core:notify', source, _U('admin_money_removed', targetName, math.abs(amount), label), 'warning')
        TriggerClientEvent('rp_core:notify', target, _U('admin_money_taken', math.abs(amount), label, actor), 'warning')
    end
end, false)

RegisterNetEvent('rp_core:setJob', function(jobName)
    local src = source
    setJob(src, jobName)
end)

exports('GetPlayerData', function(source)
    return RP.players[source]
end)

exports('SetPlayerJob', function(source, jobName)
    return setJob(source, jobName)
end)

exports('AddMoney', function(source, amount, account, options)
    return addMoney(source, amount, account, options)
end)

exports('GetPlayersByJob', function(jobName)
    return getPlayersByJob(jobName)
end)

exports('GetStatus', function(source)
    local player = ensurePlayer(source)
    return player.status
end)

exports('SetStatus', function(source, status)
    setStatus(source, status)
end)

exports('AdjustLedger', function(account, amount)
    return adjustLedger(account, amount)
end)

exports('GetLedger', function()
    return RP.ledger
end)

RP.ensurePlayer = ensurePlayer
RP.setStatus = setStatus
RP.setJob = setJob
RP.addMoney = addMoney
RP.getPlayersByJob = getPlayersByJob
RP.isManagement = isManagement
RP.config = RPConfig
RP.players = RP.players
RP.characters = RP.characters
RP.activeSlots = RP.activeSlots
RP.ledger = RP.ledger
RP.database = Database
RP.adjustLedger = adjustLedger
_G.RP_CORE = RP

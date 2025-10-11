
local QBCore = exports['qb-core']:GetCoreObject()
local Log = require 'server/logs.lua'

local CrimePerms = {}
CrimePerms.AllowedCrimes = {
    ['roubo_loja'] = {'gang', 'mafia', 'cartel'},
    ['roubo_banco'] = {'mafia', 'cartel'},
    ['carjacking'] = {'gang', 'mafia'},
    ['trafico'] = {'gang', 'mafia', 'cartel'},
    ['assalto_cidadao'] = {'gang'},
    ['furto'] = {'gang', 'mafia', 'cartel', 'civil'},
    ['corrupcao'] = {'mafia', 'cartel'}
}

CrimePerms.RequiredItems = {
    ['roubo_loja'] = {'weapon_pistol'},
    ['roubo_banco'] = {'weapon_smg', 'drill'},
    ['carjacking'] = {'weapon_knife'},
    ['trafico'] = {'drug_package'},
    ['assalto_cidadao'] = {'weapon_bat'},
    ['furto'] = {'lockpick'},
    ['corrupcao'] = {'money'}
}

-- Organizações Criminosas
local Orgs = {}
Orgs.List = {}

-- Criar organização
RegisterCommand('criarorg', function(source, args)
    local src = source
    local name = args[1]
    if not name then return end
    Orgs.List[name] = {chefe = src, membros = {[src] = 'chefe'}}
    TriggerClientEvent('QBCore:Notify', src, 'Organização '..name..' criada!', 'success')
end)

-- Entrar organização
RegisterCommand('entrarorg', function(source, args)
    local src = source
    local name = args[1]
    if Orgs.List[name] then
        Orgs.List[name].membros[src] = 'membro'
        TriggerClientEvent('QBCore:Notify', src, 'Entraste na organização '..name, 'success')
    end
end)

-- Sair organização
RegisterCommand('sairorg', function(source, args)
    local src = source
    for org, data in pairs(Orgs.List) do
        if data.membros[src] then
            data.membros[src] = nil
            TriggerClientEvent('QBCore:Notify', src, 'Saíste da organização '..org, 'primary')
            break
        end
    end
end)

-- Verificar permissão para crime
function CrimePerms.CanDoCrime(src, crime)
    for org, data in pairs(Orgs.List) do
        if data.membros[src] then
            for _, allowed in ipairs(CrimePerms.AllowedCrimes[crime] or {}) do
                if org:lower():find(allowed) then
                    return true, org
                end
            end
        end
    end
    -- Se for civil
    if CrimePerms.AllowedCrimes[crime] then
        for _, allowed in ipairs(CrimePerms.AllowedCrimes[crime]) do
            if allowed == 'civil' then return true, 'civil' end
        end
    end
    return false
end


-- Handler para tentativa de crime
RegisterNetEvent('pt-crime:tentarCrime', function(crime)
    local src = source
    local can, org = CrimePerms.CanDoCrime(src, crime)
    local Player = QBCore.Functions.GetPlayer(src)
    local reason = ''
    if not can then
        reason = 'Sem permissão organizacional'
        TriggerClientEvent('QBCore:Notify', src, 'Não tens permissão para este crime!', 'error')
        Log.CrimeAttempt(src, crime, org, false, reason)
        return
    end
    -- Verificar itens obrigatórios
    local required = CrimePerms.RequiredItems[crime] or {}
    for _, item in ipairs(required) do
        if not Player.Functions.GetItemByName(item) then
            reason = 'Falta o item: '..item
            TriggerClientEvent('QBCore:Notify', src, 'Precisas de '..item..' para este crime!', 'error')
            Log.CrimeAttempt(src, crime, org, false, reason)
            return
        end
    end
    -- Sucesso
    reason = 'Todos os requisitos cumpridos'
    TriggerClientEvent('QBCore:Notify', src, 'Podes cometer o crime!', 'success')
    Log.CrimeAttempt(src, crime, org, true, reason)
end)

exports('CanDoCrime', CrimePerms.CanDoCrime)

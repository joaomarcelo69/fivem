local QBCore = exports['qb-core']:GetCoreObject()
local Log = {}

local DISCORD_WEBHOOK = '' -- Coloca aqui o teu webhook do Discord

function Log.CrimeAttempt(src, crime, org, success, reason)
    local Player = QBCore.Functions.GetPlayer(src)
    local name = Player and Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname or 'Desconhecido'
    local msg = string.format('[CRIME] %s (ID: %s, Org: %s) tentou %s: %s (%s)', name, src, org or 'civil', crime, success and 'SUCESSO' or 'FALHA', reason or 'N/A')
    print(msg)
    if DISCORD_WEBHOOK ~= '' then
        PerformHttpRequest(DISCORD_WEBHOOK, function() end, 'POST', json.encode({
            username = 'RP Portugal - Crimes',
            embeds = {{
                title = 'Crime Tentado',
                description = msg,
                color = success and 65280 or 16711680,
                fields = {
                    {name = 'Jogador', value = name, inline = true},
                    {name = 'ID', value = tostring(src), inline = true},
                    {name = 'Organização', value = org or 'civil', inline = true},
                    {name = 'Crime', value = crime, inline = true},
                    {name = 'Resultado', value = success and 'SUCESSO' or 'FALHA', inline = true},
                    {name = 'Motivo', value = reason or 'N/A', inline = false}
                },
                timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ')
            }}
        }), {['Content-Type'] = 'application/json'})
    end
end

return Log

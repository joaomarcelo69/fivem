local MOTD = {
    '📜 RP Lusitano — segue as leis portuguesas, valoriza a vida.',
    '💬 Junta-te ao Discord oficial para whitelists e eventos.',
    '⚖️ Denúncias? Usa /chamaradm com descrição clara do ocorrido.'
}

AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
    local projectName = GetConvar('sv_projectName', 'RP Lusitano')
    print(('[WELCOME] Jogador %s está a ligar-se a %s.'):format(name, projectName))

    for _, motd in ipairs(MOTD) do
        TriggerClientEvent('welcome:showWelcome', source, motd)
    end
end)

RegisterCommand('motd', function(source)
    if source == 0 then
        print('[WELCOME] Este comando deve ser usado dentro do jogo.')
        return
    end

    for _, motd in ipairs(MOTD) do
        TriggerClientEvent('welcome:showWelcome', source, motd)
    end
end, false)

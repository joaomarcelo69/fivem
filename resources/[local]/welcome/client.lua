local welcomeMessages = {
    'Bem-vindo(a) ao RP Lusitano — viva Portugal no GTA V!',
    'Registe a sua identidade com /identidade <nome> <apelido>.',
    'Situações de emergência? Utilize /112 e aguarde no local.',
    'Consulte o guia em /ajuda para regras de roleplay realistas.'
}

RegisterNetEvent('welcome:showWelcome', function(message)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(message)
    EndTextCommandThefeedPostTicker(false, true)
end)

AddEventHandler('onClientMapStart', function()
    for _, message in ipairs(welcomeMessages) do
        TriggerEvent('welcome:showWelcome', message)
        Citizen.Wait(5000)
    end
end)

local QBCore = exports['qb-core']:GetCoreObject()

local animacoes = {
    {label = 'Apontar', dict = 'anim@mp_point', anim = 'task_mp_pointing', key = 'B'},
    {label = 'Cruzar os Braços', dict = 'amb@world_human_hang_out_street@male_b@idle_a', anim = 'idle_a', key = 'X'},
    {label = 'Assobiar', dict = 'rcmnigel1c', anim = 'hailing_whistle_waive_a', key = 'Z'},
    {label = 'Levantar os Braços', dict = 'random@arrests@busted', anim = 'idle_a', key = 'G'},
    {label = 'Pensar', dict = 'anim@amb@casino@hangout@ped_male@stand@02b@idles', anim = 'idle_a', key = 'H'},
    {label = 'Dançar', dict = 'anim@amb@nightclub@dancers@club_ambientpeds@', anim = 'mi-hi_amb_club_13_v2_male^6', key = 'K'},
    {label = 'Interação: Aperto de Mão', dict = 'mp_ped_interaction', anim = 'handshake_guy_a', key = 'L'},
    {label = 'Interação: Abraço', dict = 'mp_ped_interaction', anim = 'kisses_guy_a', key = 'J'}
}

-- Carregar animações
function CarregarAnim(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(10)
    end
end

-- Atalhos rápidos
CreateThread(function()
    for _, anim in ipairs(animacoes) do
        RegisterKeyMapping('ptanim_'..anim.key, 'Animação: '..anim.label, 'keyboard', anim.key)
        RegisterCommand('ptanim_'..anim.key, function()
            local playerPed = PlayerPedId()
            CarregarAnim(anim.dict)
            TaskPlayAnim(playerPed, anim.dict, anim.anim, 8.0, -8.0, -1, 49, 0, false, false, false)
        end, false)
    end
end)

-- Menu NUI
RegisterCommand('interacoes', function()
    SetNuiFocus(true, true)
    SendNUIMessage({action = 'abrirMenu', animacoes = animacoes})
end, false)

RegisterNUICallback('executarAnim', function(data, cb)
    local anim = animacoes[data.index]
    if anim then
        local playerPed = PlayerPedId()
        CarregarAnim(anim.dict)
        TaskPlayAnim(playerPed, anim.dict, anim.anim, 8.0, -8.0, -1, 49, 0, false, false, false)
    end
    cb('ok')
end)

RegisterNUICallback('fecharMenu', function(_, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

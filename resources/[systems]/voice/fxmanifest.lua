fx_version 'cerulean'
game 'gta5'

lua54 'yes'

author 'Comunidade RP Lusitana'
description 'Integração de voz portuguesa com rádios profissionais e modos de proximidade otimizados.'

dependency '[core]/rp_core'

shared_script 'config.lua'

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

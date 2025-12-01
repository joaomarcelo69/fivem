fx_version 'cerulean'
game 'gta5'

lua54 'yes'

author 'Comunidade RP Lusitana'
description 'Sistema habitacional português com compra, impostos municipais e armazéns residenciais.'

dependency '[core]/rp_core'
dependency '[systems]/inventory'

shared_script 'config.lua'

server_scripts {
    'server/main.lua'
}

client_scripts {
    'client/main.lua'
}

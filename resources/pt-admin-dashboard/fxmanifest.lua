fx_version 'cerulean'
game 'gta5'

author 'PT Dev'
description 'Painel de Administração Web em tempo real para FiveM'
version '1.0.0'

server_script 'server/main.lua'
client_script 'client/main.lua'
ui_page 'web/index.html'

files {
    'web/index.html',
    'web/style.css',
    'web/app.js'
}

dependency 'qb-core'

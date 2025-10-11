dependency 'qb-core'
fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'PT Admin AI'
description 'Sistema de IA Administrativo Português - Assistente Virtual Inteligente'
author 'PT-RP'
version '1.0.0'

shared_scripts {
    'config.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
    'server/monitoring.lua'
}

client_scripts {
    'client/main.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/robot.png',
    'html/voice.mp3'
}

client_scripts {
    'client/*.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/script.js',
    'html/style.css',
    'html/assets/*.png'
}

dependencies {
    'qb-core',
    'oxmysql'
}
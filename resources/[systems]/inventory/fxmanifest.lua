fx_version 'cerulean'
game 'gta5'

lua54 'yes'

author 'Comunidade RP Lusitana'
description 'Inventário modular e otimizado para roleplay português com muitos detalhes por item.'

dependency '[core]/rp_core'

ui_page 'ui/index.html'

files {
    'ui/index.html',
    'ui/styles.css',
    'ui/app.js'
}

shared_scripts {
    '@rp_core/shared/locales.lua'
}

server_scripts {
    'server/main.lua'
}

client_scripts {
    'client/main.lua'
}

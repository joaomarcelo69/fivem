fx_version 'cerulean'
game 'gta5'

author 'RP Portugal'
description 'Sistema de Permissões de Crimes e Organizações Criminosas'
version '1.0.0'

shared_script '@qb-core/shared/locale.lua'
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}
client_scripts {
    'client/main.lua'
}
ui_page 'html/index.html'
files {
    'html/index.html',
    'html/style.css',
    'html/app.js'
}
dependency 'qb-core'

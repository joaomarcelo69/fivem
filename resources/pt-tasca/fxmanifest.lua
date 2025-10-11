fx_version 'cerulean'
game 'gta5'

author 'RP Portugal'
description 'Restaurante Tasca Portuguesa com cozinha tradicional e serviço de clientes'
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
    'html/app.js',
    'html/receitas.json'
}
dependency 'qb-core'

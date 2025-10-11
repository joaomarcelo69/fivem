fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'PT Banking Loans'
description 'Sistema Completo de Empréstimos Bancários Portugueses'
author 'PT-RP'
version '1.0.0'

shared_scripts {
    'config.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
    'server/payments.lua',
    'server/integrations.lua'
}

client_scripts {
    'client/*.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/script.js',
    'html/style.css'
}

dependencies {
    'pt-advanced-economy',
    'qb-core',
    'oxmysql'
}
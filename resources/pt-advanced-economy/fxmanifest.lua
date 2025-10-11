fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'RP Portugal Advanced Team'
description 'Advanced Portuguese Economy System - Real economic simulation'
version '2.0.0'

shared_scripts {
    '@qb-core/shared/locale.lua',
    'shared/*.lua'
}

client_scripts {
    'client/*.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/*.lua'
}

files {
    'html/**/*'
}

ui_page 'html/index.html'

dependencies {
    'qb-core',
    'oxmysql'
}
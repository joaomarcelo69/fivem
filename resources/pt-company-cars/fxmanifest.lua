fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Portuguese FiveM Community'
description 'Realistic Portuguese Company Car System - Hierarquia portuguesa realista'
version '1.0.0'

shared_scripts {
    '@qb-core/shared/locale.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

dependencies {
    'qb-core',
    'oxmysql'
}
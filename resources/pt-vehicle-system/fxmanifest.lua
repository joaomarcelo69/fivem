fx_version 'cerulean'
game 'gta5'

name 'pt-vehicle-system'
description '🇵🇹 Sistema Completo de Veículos Português - Stands, Rent-a-car, Táxi/Uber'
author 'Portuguese FiveM Community'
version '1.0.0'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client/main.lua',
    'client/transport.lua',
    'client/business_empire.lua',
    'client/logistics.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
    'server/transport.lua',
    'server/business_empire.lua',
    'server/logistics.lua'
}

dependencies {
    'qb-core',
    'oxmysql',
    'qb-target',
    'qb-menu'
}

lua54 'yes'
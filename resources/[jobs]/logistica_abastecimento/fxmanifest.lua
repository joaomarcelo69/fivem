fx_version 'cerulean'
game 'gta5'

lua54 'yes'

dependencies {
    'rp_core',
    'inventory',
    'comercio'
}

shared_scripts {
    'config.lua',
    '@rp_core/shared/locales.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

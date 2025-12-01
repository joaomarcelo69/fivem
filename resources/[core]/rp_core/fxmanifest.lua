fx_version 'cerulean'
game 'gta5'

lua54 'yes'

author 'Comunidade RP Lusitana'
description 'Núcleo de sistemas para servidor roleplay português com identidade, economia e estatutos sociais.'

shared_scripts {
    'config.lua',
    'shared/locales.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/database.lua',
    'server/main.lua',
    'server/economy.lua',
    'server/status.lua'
}

client_scripts {
    'client/main.lua',
    'client/status.lua'
}

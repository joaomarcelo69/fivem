fx_version 'cerulean'
game 'gta5'

lua54 'yes'

name 'rp_anticheat'
author 'Comunidade RP Lusitana'
description 'Monitorização ligeira de anticheat para o RP Lusitano.'

shared_script '@rp_core/shared/locales.lua'

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

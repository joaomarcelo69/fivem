fx_version 'cerulean'
game 'gta5'

name 'rp_job_hubs'
author 'LusitanoRP'
description 'Hubs de emprego portugueses com locais, viaturas e kits dedicados.'

shared_script '@rp_core/shared/locale.lua'

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

dependencies {
    'rp_core'
}

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'RP Portugal Team'
description 'Portuguese resource for RP Portugal server'
version '1.0.0'

shared_scripts {
    '@qb-core/shared/locale.lua',
    'locale/pt.lua',
    'shared/*.lua'
}

client_scripts {
    'client/*.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/*.lua'
}

-- Uncomment if using UI
-- ui_page 'html/index.html'
-- files {
--     'html/**/*'
-- }

dependencies {
    'qb-core',
    'oxmysql'
}

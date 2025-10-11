fx_version 'cerulean'
game 'gta5'

author 'PT Dev'
description 'Monitorização de saúde do servidor: recursos, latência, jobs, DB'
version '1.0.0'

server_script 'server/main.lua'

dependencies {
  'qb-core',
  'oxmysql'
}

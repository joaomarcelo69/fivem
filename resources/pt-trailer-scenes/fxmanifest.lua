fx_version 'cerulean'
game 'gta5'

name 'pt-trailer-scenes'
author 'PT Server Promo Kit'
description 'Orchestrates in-game scenes to showcase server features for the promo.'
version '1.0.0'

client_scripts {
  'client/main.lua'
}

server_scripts {
  'server/main.lua'
}

dependencies {
  'pt-trailer-capture'
}

lua54 'yes'

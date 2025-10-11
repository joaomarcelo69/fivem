#!/bin/bash

# Resource Template Generator for FiveM Server
# Creates standardized Portuguese resources

if [ -z "$1" ]; then
    echo "Usage: ./create_resource.sh <resource-name>"
    echo "Example: ./create_resource.sh pt-banking"
    exit 1
fi

RESOURCE_NAME="$1"
RESOURCE_DIR="/workspaces/fivem/resources/$RESOURCE_NAME"

if [ -d "$RESOURCE_DIR" ]; then
    echo "❌ Resource $RESOURCE_NAME already exists!"
    exit 1
fi

echo "🇵🇹 Creating new Portuguese resource: $RESOURCE_NAME"

# Create resource directory
mkdir -p "$RESOURCE_DIR"
mkdir -p "$RESOURCE_DIR/client"
mkdir -p "$RESOURCE_DIR/server"
mkdir -p "$RESOURCE_DIR/shared"
mkdir -p "$RESOURCE_DIR/html"
mkdir -p "$RESOURCE_DIR/locale"

# Create fxmanifest.lua
cat > "$RESOURCE_DIR/fxmanifest.lua" << 'MANIFEST'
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
MANIFEST

# Create basic client script
cat > "$RESOURCE_DIR/client/main.lua" << 'CLIENT'
local QBCore = exports['qb-core']:GetCoreObject()

-- Resource initialization
CreateThread(function()
    print('^2[' .. GetCurrentResourceName() .. '] ^7Resource loaded successfully!')
end)

-- Add your client-side code here
CLIENT

# Create basic server script
cat > "$RESOURCE_DIR/server/main.lua" << 'SERVER'
local QBCore = exports['qb-core']:GetCoreObject()

-- Resource initialization
CreateThread(function()
    print('^2[' .. GetCurrentResourceName() .. '] ^7Server-side loaded successfully!')
end)

-- Add your server-side code here
SERVER

# Create Portuguese locale
cat > "$RESOURCE_DIR/locale/pt.lua" << 'LOCALE'
local Translations = {
    -- Add your Portuguese translations here
    ['resource_loaded'] = 'Recurso carregado com sucesso!',
    ['error_occurred'] = 'Ocorreu um erro: %s',
    ['success_message'] = 'Operação realizada com sucesso!',
}

Lang = Locale:new({
    phrases = Translations,
    warnOnMissing = true
})
LOCALE

# Create README
cat > "$RESOURCE_DIR/README.md" << README
# $RESOURCE_NAME

Recurso português para servidor RP Portugal.

## Características

- 🇵🇹 Totalmente em português
- ⚙️ Compatível com QBCore
- 🚀 Otimizado para performance

## Instalação

1. Adicione \`ensure $RESOURCE_NAME\` ao seu server.cfg
2. Reinicie o servidor

## Configuração

Configure as opções em \`shared/config.lua\`.

## Suporte

Para suporte, contacte a equipa RP Portugal.
README

echo "✅ Resource $RESOURCE_NAME created successfully!"
echo "📁 Location: $RESOURCE_DIR"
echo "📝 Don't forget to add 'ensure $RESOURCE_NAME' to your server.cfg"

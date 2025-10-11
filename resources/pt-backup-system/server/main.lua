local backupDir = 'backups/'

local function safeExec(cmd)
    if os and os.execute then
        local ok, _, code = os.execute(cmd)
        if not ok or code ~= 0 then
            print('[Backup] Falha ao executar: '..cmd..' (code: '..tostring(code)..')')
        end
        return ok
    else
        print('[Backup] os.execute indisponível; comando ignorado: '..cmd)
        return false
    end
end
local criticalFiles = {
    'server-data/db/',
    'server-data/sql/',
    'resources/pt-advanced-economy/',
    'resources/pt-banking-loans/',
    'resources/pt-vehicle-system/'
}

-- Cria diretório de backup se não existir
pcall(function()
    local ok = os.rename(backupDir, backupDir)
    if not ok then
        safeExec('mkdir -p ' .. backupDir)
    end
end)

-- Função para backup
function BackupAll()
    local date = os.date('%Y%m%d_%H%M%S')
    for _, path in ipairs(criticalFiles) do
    local cmd = string.format('cp -r %s %s/backup_%s', path, backupDir, date)
    safeExec(cmd)
    end
    print('[Backup] Backup completo realizado em ' .. date)
end

-- Comando manual
RegisterCommand('backupnow', function(source)
    if source == 0 then
        BackupAll()
    end
end, false)

-- Backup automático a cada 6 horas
CreateThread(function()
    while true do
        Wait(21600000) -- 6 horas
        BackupAll()
    end
end)

-- Restauração manual de backup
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
RegisterCommand('restorebackup', function(source, args)
    if source == 0 and args[1] then
        local backup = args[1]
    local cmd = string.format('cp -r backups/%s/* ./', backup)
    safeExec(cmd)
        print('[Backup] Backup restaurado: ' .. backup)
    end
end, false)

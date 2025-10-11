-- Hot reload de recursos modificados
local lastCheck = os.time()
local checkInterval = 60 -- segundos
local watchedResources = {
    'pt-advanced-economy',
    'pt-banking-loans',
    'pt-vehicle-system',
    'pt-anticheat',
    'pt-inventory-guard'
}

function CheckForUpdates()
    for _, res in ipairs(watchedResources) do
        local path = 'resources/' .. res
        local cmd = string.format('find %s -type f -newermt "$(date -d @%d)"', path, lastCheck)
        local result = ''
        if io and io.popen then
            local handle = io.popen(cmd)
            if handle then
                result = handle:read("*a") or ''
                handle:close()
            end
        else
            -- Fallback simples: sempre reinicia se não puder verificar
            result = 'changed'
        end
        if result ~= '' then
            print('[HotReload] Alterações detectadas em ' .. res .. ', reiniciando...')
            ExecuteCommand('restart ' .. res)
        end
    end
    lastCheck = os.time()
end

CreateThread(function()
    while true do
        Wait(checkInterval * 1000)
        CheckForUpdates()
    end
end)

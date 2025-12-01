local warningKey = {
    hunger = 'hunger_warning',
    thirst = 'thirst_warning',
    stress = 'stress_warning'
}

local function clamp(value)
    if value < 0 then
        return 0
    elseif value > 100 then
        return 100
    end
    return value
end

CreateThread(function()
    local RP = _G.RP_CORE
    while not RP do
        Wait(100)
        RP = _G.RP_CORE
    end

    for statusName, config in pairs(RP.config.Status) do
        CreateThread(function()
            local interval = (config.tickMinutes or 5) * 60 * 1000
            while true do
                Wait(interval)

                for src, player in pairs(RP.players) do
                    if player and player.status then
                        local current = player.status[statusName] or config.start or 50
                        local nextValue = clamp(current + (config.step or 0))
                        player.status[statusName] = nextValue

                        local warn = config.warning or 0
                        local shouldWarn
                        if config.warnWhenAbove then
                            shouldWarn = nextValue >= warn
                        else
                            shouldWarn = nextValue <= warn
                        end

                        if shouldWarn then
                            local key = warningKey[statusName]
                            if key then
                                TriggerClientEvent('rp_core:notify', src, _U(key), 'warning')
                            end
                        end

                        TriggerClientEvent('rp_core:statusSync', src, player.status)
                        if RP.database and RP.database.saveStatus then
                            RP.database.saveStatus(player.identifier, player.slot, player.status)
                        end
                    end
                end
            end
        end)
    end
end)

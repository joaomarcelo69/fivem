-- pt-anticheat/server/logs.lua
-- Logging utility for anti-cheat events

local dedupeCache = {}

local function logToDiscord(title, description, color)
    -- Placeholder: Replace with your Discord webhook URL
    local webhook = GetConvar('discord_webhook_anticheat', '')
    if webhook == '' then return end
    local window = tonumber(GetConvar('anticheat_log_dedupe_window', '60')) or 60
    if window > 0 then
        local key = (title or '')..'|'..(description or '')
        local now = os.time()
        local last = dedupeCache[key]
        if last and (now - last) < window then
            return -- dedupe: evita spam do mesmo log num curto espaço de tempo
        end
        dedupeCache[key] = now
    end
    local embed = {
        {
            ["title"] = title,
            ["description"] = description,
            ["color"] = color or 16711680,
            ["footer"] = { ["text"] = os.date("%d/%m/%Y %H:%M:%S") }
        }
    }
    PerformHttpRequest(webhook, function() end, 'POST', json.encode({embeds = embed}), { ['Content-Type'] = 'application/json' })
end

return {
    logToDiscord = logToDiscord
}

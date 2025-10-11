Config = {}

-- Proteções ativadas
Config.SpeedHack = true
Config.TeleportHack = true
Config.GodMode = true
Config.NoClip = true
Config.InfiniteAmmo = true
Config.VehicleSpawn = true
Config.WeaponSpawn = true

-- Limites
Config.MaxSpeed = 150 -- velocidade máxima a pé (km/h)
Config.MaxVehicleSpeed = 500 -- velocidade máxima de veículo
Config.TeleportDistance = 100 -- distância máxima de teleport
Config.DamageCheck = 10 -- intervalo de verificação de dano (segundos)

-- Ações
Config.Action = 'kick' -- kick, ban, warn
Config.LogWebhook = false -- Discord webhook para logs
Config.BanTime = 604800 -- 7 dias em segundos

-- Whitelist de admins (steamid)
Config.AdminWhitelist = {
    'steam:110000100000000',
    'steam:110000100000001'
}

-- Veículos permitidos para spawn (jobs específicos)
Config.AllowedVehicles = {
    police = { 'police', 'police2', 'sheriff' },
    ambulance = { 'ambulance' },
    fire = { 'firetruk' }
}
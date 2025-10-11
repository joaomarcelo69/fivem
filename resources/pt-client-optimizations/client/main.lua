-- pt-client-optimizations/client/main.lua
-- Reduz carga nos PCs dos jogadores ajustando densidades, dispatch e cams.

local function getConvarNum(name, def)
    local v = GetConvar(name, tostring(def))
    local n = tonumber(v)
    return n or def
end

local function getConvarBool(name, def)
    local v = GetConvar(name, def and 'true' or 'false')
    return v == 'true' or v == '1'
end

local cfg = {
    veh = getConvarNum('pt_opt_vehicle_density', 0.4),
    ped = getConvarNum('pt_opt_ped_density', 0.4),
    parked = getConvarNum('pt_opt_parked_density', 0.3),
    scenario = getConvarNum('pt_opt_scenario_density', 0.4),
    disableIdleCam = getConvarBool('pt_opt_disable_idle_cam', true),
    disableDispatch = getConvarBool('pt_opt_disable_dispatch', true)
}

-- Modo FPS (presets mais agressivos por jogador)
local fpsMode = false
local fpsPreset = {
    veh = 0.15,
    ped = 0.20,
    parked = 0.10,
    scenario = 0.15
}

local function notifyFPS(msg)
    -- Tenta usar chat se existir; senão faz print
    TriggerEvent('chat:addMessage', { color = { 0, 200, 0 }, args = { 'FPS', msg } })
    print(('[FPS] %s'):format(msg))
end

RegisterCommand('fps', function()
    fpsMode = not fpsMode
    if fpsMode then
        notifyFPS('Modo FPS ATIVADO (densidades reduzidas)')
    else
        notifyFPS('Modo FPS DESATIVADO (densidades padrão do servidor)')
    end
end, false)

-- Export para alternar via outros recursos
exports('toggleFpsMode', function(state)
    if type(state) == 'boolean' then
        fpsMode = state
    else
        fpsMode = not fpsMode
    end
    notifyFPS(fpsMode and 'Modo FPS ATIVADO' or 'Modo FPS DESATIVADO')
    return fpsMode
end)

-- Atualiza cfg periodicamente para permitir tunning via setr sem restart
CreateThread(function()
    while true do
        cfg.veh = getConvarNum('pt_opt_vehicle_density', cfg.veh)
        cfg.ped = getConvarNum('pt_opt_ped_density', cfg.ped)
        cfg.parked = getConvarNum('pt_opt_parked_density', cfg.parked)
        cfg.scenario = getConvarNum('pt_opt_scenario_density', cfg.scenario)
        cfg.disableIdleCam = getConvarBool('pt_opt_disable_idle_cam', cfg.disableIdleCam)
        cfg.disableDispatch = getConvarBool('pt_opt_disable_dispatch', cfg.disableDispatch)
        Wait(10000)
    end
end)

-- Loop de otimização: precisa ser por frame para densidades
CreateThread(function()
    while true do
        -- Seleciona preset conforme modo FPS
        local dv = fpsMode and fpsPreset.veh or cfg.veh
        local dp = fpsMode and fpsPreset.ped or cfg.ped
        local dpark = fpsMode and fpsPreset.parked or cfg.parked
        local dsc = fpsMode and fpsPreset.scenario or cfg.scenario

        -- Densidades por frame
        SetVehicleDensityMultiplierThisFrame(dv)
        SetPedDensityMultiplierThisFrame(dp)
        SetRandomVehicleDensityMultiplierThisFrame(dv)
        SetParkedVehicleDensityMultiplierThisFrame(dpark)
        SetScenarioPedDensityMultiplierThisFrame(dsc, dsc)

        -- Idle cam
        if cfg.disableIdleCam then
            InvalidateIdleCam()
            InvalidateVehicleIdleCam()
        end

        Wait(0)
    end
end)

-- Desativar dispatch/serviços de emergência e lixo ambient
CreateThread(function()
    if cfg.disableDispatch then
        local services = {1,2,3,4,5,6,7,8,9,10,11,12} -- vários dispatch types
        for _, s in ipairs(services) do
            EnableDispatchService(s, false)
        end
        SetGarbageTrucks(false)
        SetRandomBoats(false)
        SetCreateRandomCops(false)
        SetCreateRandomCopsOnScenarios(false)
        SetCreateRandomCopsNotOnScenarios(false)
    end
end)

-- Remover recompensas de veículos (armas) para reduzir pickups
CreateThread(function()
    while true do
        local p = PlayerId()
        DisablePlayerVehicleRewards(p)
        Wait(1000)
    end
end)

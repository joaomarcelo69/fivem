local function tpTo(coords, heading)
    local ped = PlayerPedId()
    RequestCollisionAtCoord(coords.x, coords.y, coords.z)
    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false)
    if heading then SetEntityHeading(ped, heading) end
end

local function spawnVehicle(model, coords, heading)
    local m = GetHashKey(model)
    RequestModel(m)
    while not HasModelLoaded(m) do Wait(0) end
    local veh = CreateVehicle(m, coords.x, coords.y, coords.z, heading or 0.0, true, false)
    SetVehicleOnGroundProperly(veh)
    SetVehicleEngineOn(veh, true, true, false)
    SetVehicleDirtLevel(veh, 0.0)
    SetVehicleDoorsLocked(veh, 1)
    SetEntityAsNoLongerNeeded(veh)
    return veh
end

local function play(seq)
    -- delegate to capture resource
    TriggerEvent('pt-trailer:playSequence', seq)
end

local function scene_city()
    -- Pan cidade geral
    play({ label='Cidade', start=vector3(-75.0,-818.0,45.0), lookAt=vector3(-50.0,-900.0,35.0), to=vector3(-120.0,-1030.0,55.0), duration=8000, text='RP Portugal • Cidade Viva', overlay=true })
end

local function scene_hospital()
    tpTo(vector3(307.0, -594.0, 43.3))
    play({ label='Hospital', start=vector3(328.0,-575.0,60.0), lookAt=vector3(298.0,-584.0,43.0), to=vector3(350.0,-595.0,53.0), duration=7000, text='EMS • Saúde & Resgate', overlay=true })
end

local function scene_police()
    local veh = spawnVehicle('police3', vector3(440.0, -993.0, 25.0), 90.0)
    play({ label='Polícia', start=vector3(448.0,-995.0,60.0), lookAt=vector3(438.0,-982.0,30.0), to=vector3(416.0,-1007.0,45.0), duration=7000, text='Polícia • Justiça e Ordem', overlay=true })
end

local function scene_commerce()
    play({ label='Comércio', start=vector3(-1194.0,-892.0,30.0), lookAt=vector3(-1196.0,-906.0,13.0), to=vector3(-1182.0,-914.0,20.0), duration=7000, text='Comércio • Restaurantes', overlay=true })
end

local function scene_port()
    play({ label='Logística', start=vector3(1045.0,-2915.0,60.0), lookAt=vector3(1200.0,-3000.0,20.0), to=vector3(1300.0,-3230.0,50.0), duration=8000, text='Logística • Trabalhos', overlay=true })
end

local director = {
    scene_city,
    scene_hospital,
    scene_police,
    scene_commerce,
    scene_port,
}

RegisterNetEvent('pt-trailer-scenes:run')
AddEventHandler('pt-trailer-scenes:run', function()
    for _, fn in ipairs(director) do
        fn()
        Wait(900)
    end
end)

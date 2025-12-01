local function draw3DText(coords, text)
    local onScreen, _x, _y = World3dToScreen2d(coords.x, coords.y, coords.z)
    if not onScreen then return end

    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry('STRING')
    SetTextCentre(true)
    AddTextComponentString(text)
    DrawText(_x, _y)
end

RegisterNetEvent('ambiente_pt:announce', function(message)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(message)
    EndTextCommandThefeedPostTicker(false, true)
end)

local function ensureAnim(dict)
    if not HasAnimDictLoaded(dict) then
        RequestAnimDict(dict)
        while not HasAnimDictLoaded(dict) do
            Wait(0)
        end
    end
end

CreateThread(function()
    local points = AmbientePTConfig and AmbientePTConfig.hotspots or {}
    local sleep = 500

    while true do
        local ped = PlayerPedId()
        local pCoords = GetEntityCoords(ped)
        local closest = false

        for _, hotspot in ipairs(points) do
            local dist = #(pCoords - hotspot.coords)
            if dist < (hotspot.radius + 6.0) then
                closest = true
                DrawMarker(25, hotspot.coords.x, hotspot.coords.y, hotspot.coords.z - 0.98, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, hotspot.radius, hotspot.radius, 0.8, hotspot.markerColor[1], hotspot.markerColor[2], hotspot.markerColor[3], 120, false, false, 2, nil, nil, false)
                if dist <= hotspot.radius then
                    draw3DText(hotspot.coords + vector3(0.0, 0.0, 0.8), ('%s ~n~%s'):format(hotspot.label, hotspot.prompt or 'Pressione E'))
                    if IsControlJustReleased(0, 38) then -- E
                        if hotspot.animation and hotspot.animation.dict then
                            ensureAnim(hotspot.animation.dict)
                            TaskPlayAnim(ped, hotspot.animation.dict, hotspot.animation.name or 'base', 4.0, -4.0, 3000, 49, 0, false, false, false)
                        end
                        TriggerServerEvent('ambiente_pt:claimHotspot', hotspot.id)
                    end
                end
            end
        end

        if closest then
            sleep = 0
        else
            sleep = 800
        end

        Wait(sleep)
    end
end)

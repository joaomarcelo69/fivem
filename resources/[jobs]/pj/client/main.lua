local onDuty = false
local config = PJConfig
local currentScene = nil
local sceneBlip = nil

local function removeSceneBlip()
    if sceneBlip and DoesBlipExist(sceneBlip) then
        RemoveBlip(sceneBlip)
    end
    sceneBlip = nil
end

local function applyUniform()
    if not config or not config.uniform then return end

    local ped = PlayerPedId()
    local model = GetEntityModel(ped)
    local gender = model == GetHashKey('mp_f_freemode_01') and 'female' or 'male'
    local uniform = config.uniform[gender]
    if not uniform then return end

    if uniform.tshirt then
        SetPedComponentVariation(ped, 8, uniform.tshirt.drawable, uniform.tshirt.texture, 2)
    end
    if uniform.torso then
        SetPedComponentVariation(ped, 11, uniform.torso.drawable, uniform.torso.texture, 2)
    end
    if uniform.legs then
        SetPedComponentVariation(ped, 4, uniform.legs.drawable, uniform.legs.texture, 2)
    end
    if uniform.shoes then
        SetPedComponentVariation(ped, 6, uniform.shoes.drawable, uniform.shoes.texture, 2)
    end
    if uniform.accessory then
        SetPedComponentVariation(ped, 7, uniform.accessory.drawable, uniform.accessory.texture, 2)
    end
    if uniform.hat then
        SetPedPropIndex(ped, 0, uniform.hat.drawable, uniform.hat.texture, true)
    end
end

RegisterNetEvent('pj:setDuty', function(state, newConfig)
    onDuty = state
    if newConfig then
        config = newConfig
    end

    if onDuty then
        applyUniform()
        SetPedArmour(PlayerPedId(), config.armour or 0)
    else
        removeSceneBlip()
        currentScene = nil
        ClearPedProp(PlayerPedId(), 0)
    end
end)

RegisterNetEvent('pj:setScene', function(sceneId, data)
    currentScene = data
    removeSceneBlip()

    if not data or not data.coords then return end

    sceneBlip = AddBlipForCoord(data.coords.x, data.coords.y, data.coords.z)
    SetBlipSprite(sceneBlip, 51)
    SetBlipColour(sceneBlip, 47)
    SetBlipScale(sceneBlip, 0.85)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(data.label or 'Cena PJ')
    EndTextCommandSetBlipName(sceneBlip)
    SetNewWaypoint(data.coords.x, data.coords.y)
end)

Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        if onDuty and currentScene and currentScene.coords then
            sleep = 0
            DrawMarker(1, currentScene.coords.x, currentScene.coords.y, currentScene.coords.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.6, 1.6, 1.0, 255, 200, 50, 120, false, false, 2, false, nil, nil, false)
            local distance = #(GetEntityCoords(PlayerPedId()) - currentScene.coords)
            if distance < 2.0 then
                BeginTextCommandDisplayHelp('STRING')
                AddTextComponentSubstringPlayerName('Use ~INPUT_CONTEXT~ para recolher vestígios.')
                EndTextCommandDisplayHelp(0, false, true, 0)
            end
        end

        if onDuty and config and config.analysisLab then
            sleep = 0
            DrawMarker(1, config.analysisLab.x, config.analysisLab.y, config.analysisLab.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.2, 1.2, 1.0, 120, 180, 255, 90, false, false, 2, false, nil, nil, false)
        end
        Wait(sleep)
    end
end)

AddEventHandler('onClientResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    removeSceneBlip()
end)

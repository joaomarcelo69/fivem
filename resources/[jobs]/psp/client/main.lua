local onDuty = false
local config = PSPConfig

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

local function giveEquipment()
    if not config or not config.dutyWeapons then return end

    local ped = PlayerPedId()
    SetPedArmour(ped, config.armour or 0)
    for _, weapon in ipairs(config.dutyWeapons) do
        GiveWeaponToPed(ped, GetHashKey(weapon.weapon), weapon.ammo or 0, false, true)
    end
end

RegisterNetEvent('psp:setDuty', function(state, newConfig)
    onDuty = state
    if newConfig then
        config = newConfig
    end

    if onDuty then
        applyUniform()
        giveEquipment()
        TriggerEvent('rp_core:notify', 'Uniforme e equipamento PSP atribuídos.', 'success')
    else
        ClearPedProp(PlayerPedId(), 0)
        TriggerEvent('rp_core:notify', 'Terminou o serviço. Pode regressar à roupa civil.', 'info')
    end
end)

RegisterNetEvent('psp:receiveDispatch', function(officer, message)
    TriggerEvent('rp_core:notify', ('📞 %s solicita reforços: %s'):format(officer, message), 'warning')
end)

local onDuty = false
local kits = 0

RegisterNetEvent('inem:setDuty', function(state, remainingKits)
    onDuty = state
    kits = remainingKits or kits

    if onDuty then
        TriggerEvent('rp_core:notify', ('Está de turno no INEM. Kits disponíveis: %s'):format(kits), 'success')
    else
        TriggerEvent('rp_core:notify', 'Saiu do serviço de emergência.', 'info')
    end
end)

RegisterNetEvent('inem:treatPatient', function(health)
    local ped = PlayerPedId()
    local newHealth = math.min(health or 120, 200)
    SetEntityHealth(ped, newHealth)
    ClearPedBloodDamage(ped)
    TriggerEvent('rp_core:notify', 'Foi tratado por um profissional INEM.', 'success')
end)

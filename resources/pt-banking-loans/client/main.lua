local QBCore = exports['qb-core']:GetCoreObject()

-- Sistema Cliente de Empréstimos
local LoanClient = {}
LoanClient.NearBank = false
LoanClient.CurrentBank = nil
LoanClient.MenuOpen = false

-- Inicializar sistema cliente
CreateThread(function()
    print("🏦 Cliente de Empréstimos Portugueses carregado!")
    
    -- Criar blips dos bancos
    for _, bank in ipairs(Config.BankLocations) do
        local blip = AddBlipForCoord(bank.coords.x, bank.coords.y, bank.coords.z)
        SetBlipSprite(blip, bank.blip.sprite)
        SetBlipColour(blip, bank.blip.color)
        SetBlipScale(blip, bank.blip.scale)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(bank.name)
        EndTextCommandSetBlipName(blip)
    end
    
    -- Loop de proximidade dos bancos
    CreateThread(function()
        while true do
            local sleep = 1000
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            
            LoanClient.NearBank = false
            LoanClient.CurrentBank = nil
            
            for _, bank in ipairs(Config.BankLocations) do
                local distance = #(playerCoords - bank.coords)
                
                if distance < 10.0 then
                    sleep = 0
                    LoanClient.NearBank = true
                    LoanClient.CurrentBank = bank
                    
                    -- Desenhar marker
                    DrawMarker(1, bank.coords.x, bank.coords.y, bank.coords.z - 1.0, 
                        0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 
                        2.0, 2.0, 1.0, 
                        0, 255, 0, 100, 
                        false, true, 2, false, nil, nil, false)
                    
                    if distance < 2.0 then
                        -- Texto de interação
                        QBCore.Functions.DrawText3D(bank.coords.x, bank.coords.y, bank.coords.z + 0.5, 
                            "[E] " .. bank.name .. "\n💰 Empréstimos Bancários")
                        
                        if IsControlJustPressed(0, 38) then -- E key
                            LoanClient.OpenBankMenu(bank)
                        end
                    end
                    break
                end
            end
            
            Wait(sleep)
        end
    end)
end)

-- Abrir menu do banco
function LoanClient.OpenBankMenu(bank)
    if LoanClient.MenuOpen then return end
    
    LoanClient.MenuOpen = true
    
    -- Obter dados do jogador
    TriggerServerEvent('pt-loans:getPlayerLoans')
    
    -- Abrir interface
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "openBankMenu",
        bank = bank,
        config = Config.LoanSystem
    })
end

-- Fechar menu
function LoanClient.CloseBankMenu()
    LoanClient.MenuOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({
        action = "closeBankMenu"
    })
end

-- Callbacks NUI
RegisterNUICallback('closeBankMenu', function(data, cb)
    LoanClient.CloseBankMenu()
    cb('ok')
end)

RegisterNUICallback('submitLoanApplication', function(data, cb)
    TriggerServerEvent('pt-loans:submitApplication', data)
    cb('ok')
end)

RegisterNUICallback('manualPayment', function(data, cb)
    TriggerServerEvent('pt-loans:manualPayment', data.loanId)
    cb('ok')
end)

RegisterNUICallback('earlyRepayment', function(data, cb)
    TriggerServerEvent('pt-loans:earlyRepayment', data.loanId)
    cb('ok')
end)

RegisterNUICallback('requestLoanData', function(data, cb)
    TriggerServerEvent('pt-loans:getPlayerLoans')
    cb('ok')
end)

-- Receber dados dos empréstimos
RegisterNetEvent('pt-loans:receiveLoanData', function(data)
    SendNUIMessage({
        action = "updateLoanData",
        data = data
    })
end)

-- Comandos úteis
RegisterCommand('emprestimos', function()
    if LoanClient.NearBank and LoanClient.CurrentBank then
        LoanClient.OpenBankMenu(LoanClient.CurrentBank)
    else
        QBCore.Functions.Notify("🏦 Precisa estar num banco para aceder aos empréstimos!", "error")
    end
end, false)

RegisterCommand('meucredito', function()
    TriggerServerEvent('pt-loans:getPlayerLoans')
    Wait(1000) -- Aguardar resposta do servidor
end, false)

-- Eventos do servidor
RegisterNetEvent('pt-loans:updateInterface', function()
    if LoanClient.MenuOpen then
        TriggerServerEvent('pt-loans:getPlayerLoans')
    end
end)

-- Notificações de pagamentos
RegisterNetEvent('pt-loans:paymentReminder', function(amount, daysUntilDue)
    if daysUntilDue == 1 then
        QBCore.Functions.Notify(string.format("📅 Prestação de empréstimo vence amanhã: €%.2f", amount), "primary", 10000)
    elseif daysUntilDue == 0 then
        QBCore.Functions.Notify(string.format("💰 Prestação de empréstimo vence HOJE: €%.2f", amount), "error", 15000)
    end
end)

-- Função utilitária para desenhar texto 3D
function QBCore.Functions.DrawText3D(x, y, z, text)
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(true)
    AddTextComponentString(text)
    SetDrawOrigin(x, y, z, 0)
    DrawText(0.0, 0.0)
    local factor = (string.len(text)) / 370
    DrawRect(0.0, 0.0+0.0125, 0.017+ factor, 0.03, 0, 0, 0, 75)
    ClearDrawOrigin()
end
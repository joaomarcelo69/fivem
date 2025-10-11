# Integração: Sistema de Empréstimos + Sistema de Veículos

## 🚗 Financiamento Automóvel Integrado

### Como Funciona
Quando um jogador tenta comprar um veículo caro num stand, o sistema automaticamente oferece opções de financiamento baseadas no seu perfil creditício.

### Implementação no pt-vehicle-system

#### 1. Modificar `server/business_empire.lua`

Adicionar após a função de compra de veículos:

```lua
-- Verificar se jogador precisa de financiamento
function CheckVehicleFinancing(playerId, vehiclePrice, vehicleData)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    local playerMoney = Player.PlayerData.money.bank
    
    -- Se não tem dinheiro suficiente, sugerir financiamento
    if playerMoney < vehiclePrice then
        local citizenid = Player.PlayerData.citizenid
        local creditScore = exports['pt-banking-loans']:GetPlayerCreditScore(citizenid)
        
        if creditScore >= 300 then -- Mínimo para crédito automóvel
            TriggerEvent('pt-loans:requestVehicleFinancing', {
                price = vehiclePrice,
                vehicle_data = vehicleData,
                preferred_bank = 'BCP', -- Banco preferencial para automóveis
                player_id = playerId
            })
            return true
        else
            TriggerClientEvent('QBCore:Notify', playerId, 
                "❌ Credit score insuficiente para financiamento", "error")
            return false
        end
    end
    
    return false
end
```

#### 2. Integrar no Menu de Compra

```lua
-- No evento de compra de veículo
RegisterNetEvent('pt-vehicle-system:buyVehicle', function(vehicleModel, businessId)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    
    local vehicle = GetVehicleByModel(vehicleModel)
    local price = vehicle.price
    
    -- Verificar se tem dinheiro
    if Player.PlayerData.money.bank >= price then
        -- Compra normal
        ProcessVehiclePurchase(src, vehicleModel, businessId)
    else
        -- Oferecer financiamento
        local financingOffered = CheckVehicleFinancing(src, price, vehicle)
        if not financingOffered then
            TriggerClientEvent('QBCore:Notify', src, 
                "💳 Saldo insuficiente para compra", "error")
        end
    end
end)
```

### 3. Interface de Financiamento

#### Adicionar ao `client/business_empire.lua`:

```lua
-- Receber oferta de financiamento
RegisterNetEvent('pt-loans:showVehicleFinancingOffer', function(terms)
    -- Mostrar menu de financiamento
    local menu = {
        {
            header = "🏦 Financiamento Automóvel",
            isMenuHeader = true
        },
        {
            header = "💰 Valor do Veículo",
            txt = "€" .. terms.vehicle_info.price,
            isMenuHeader = true
        },
        {
            header = "💳 Valor a Financiar",
            txt = "€" .. terms.amount .. " (95% do valor)",
            isMenuHeader = true
        },
        {
            header = "📅 Prazo Sugerido",
            txt = terms.term_months .. " meses",
            isMenuHeader = true
        },
        {
            header = "✅ Aceitar Financiamento",
            txt = "Proceder com pedido de empréstimo",
            params = {
                event = "pt-loans:acceptVehicleFinancing",
                args = terms
            }
        },
        {
            header = "❌ Cancelar",
            txt = "Voltar ao stand",
            params = {
                event = "pt-vehicle-system:closeMenu"
            }
        }
    }
    
    exports['qb-menu']:openMenu(menu)
end)
```

## 🏠 Integração com Sistema Imobiliário

### Crédito Habitação Automático

```lua
-- No sistema de habitação
RegisterNetEvent('pt-housing:requestMortgage', function(propertyId, propertyPrice)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    local creditScore = exports['pt-banking-loans']:GetPlayerCreditScore(citizenid)
    
    if creditScore >= 400 then -- Mínimo para hipoteca
        TriggerEvent('pt-loans:requestMortgage', {
            property_id = propertyId,
            price = propertyPrice,
            preferred_bank = 'CGD', -- Caixa para habitação
            player_id = src
        })
    else
        TriggerClientEvent('QBCore:Notify', src, 
            "❌ Credit score insuficiente para crédito habitação", "error")
    end
end)
```

## 💼 Integração com Sistema Empresarial

### Crédito para Compra de Empresas

```lua
-- No pt-vehicle-system (business_empire.lua)
function CheckBusinessFinancing(playerId, businessPrice, businessData)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    local playerMoney = Player.PlayerData.money.bank
    
    if playerMoney < businessPrice then
        local citizenid = Player.PlayerData.citizenid
        local creditScore = exports['pt-banking-loans']:GetPlayerCreditScore(citizenid)
        
        if creditScore >= 500 then -- Mínimo para crédito empresarial
            TriggerEvent('pt-loans:requestBusinessLoan', {
                price = businessPrice,
                business_data = businessData,
                preferred_bank = 'ST', -- Santander para empresas
                player_id = playerId
            })
            return true
        end
    end
    
    return false
end
```

## 📊 Sistema de Scoring Integrado

### Atualização Automática de Credit Score

```lua
-- No sistema de veículos, após venda bem-sucedida
RegisterNetEvent('pt-vehicle-system:vehicleSold', function(vehicleData, salePrice)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    
    -- Melhorar credit score por transação comercial
    if salePrice >= 20000 then
        exports['pt-banking-loans']:UpdatePlayerCreditScore(citizenid, 10, "Venda de veículo de alto valor")
    elseif salePrice >= 10000 then
        exports['pt-banking-loans']:UpdatePlayerCreditScore(citizenid, 5, "Transação comercial")
    end
end)
```

## 🔧 Configuração de Integração

### Adicionar ao `config.lua` do pt-vehicle-system:

```lua
Config.LoanIntegration = {
    enabled = true,
    
    -- Valores mínimos para sugerir financiamento
    vehicle_financing = {
        min_price = 15000,        -- €15k mínimo
        max_ltv = 0.95,          -- 95% financiamento
        preferred_bank = 'BCP'
    },
    
    business_financing = {
        min_price = 50000,       -- €50k mínimo
        max_ltv = 0.80,          -- 80% financiamento
        preferred_bank = 'ST'
    },
    
    credit_score_requirements = {
        vehicle = 300,           -- Mínimo para carros
        business = 500           -- Mínimo para empresas
    }
}
```

## 📈 Benefícios da Integração

### Para Jogadores
- **Acesso facilitado** a veículos e empresas caros
- **Progressão realista** através do sistema bancário
- **Roleplay autêntico** com decisões financeiras

### Para o Servidor
- **Economia equilibrada** com fluxo de dinheiro controlado
- **Imersão aumentada** com sistema bancário real
- **Diferenciação** de outros servidores

### Para Stands/Empresas
- **Mais vendas** através do financiamento
- **Clientes diversificados** com diferentes perfis
- **Realismo comercial** português

## 🚀 Implementação Rápida

1. **Instalar pt-banking-loans** como dependência
2. **Adicionar eventos** de integração nos sistemas existentes
3. **Configurar parâmetros** conforme necessário
4. **Testar fluxos** de financiamento

## 📞 Suporte à Integração

- Documentação completa de APIs
- Exemplos de código prontos
- Eventos padronizados
- Configuração flexível
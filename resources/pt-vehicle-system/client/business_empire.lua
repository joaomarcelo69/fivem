-- 🇵🇹 Portuguese Business Empire - Client Interface
-- Business management and logistics operations

local QBCore = exports['qb-core']:GetCoreObject()
local PlayerData = QBCore.Functions.GetPlayerData()

-- UI State
local currentBusiness = nil
local businessMenu = nil
local ownedBusinesses = {}

-- Get owned businesses on load
CreateThread(function()
    Wait(2000)
    if PlayerData.citizenid then
        QBCore.Functions.TriggerCallback('pt-business:getOwnedBusinesses', function(businesses)
            ownedBusinesses = businesses
        end)
    end
end)

-- Create business NPCs and interaction points
CreateThread(function()
    Wait(1000)
    
    -- Available businesses for purchase
    local availableBusinesses = {
        {
            id = "autoeuropa_lisboa",
            name = "AutoEuropa Lisboa",
            coords = {x = -56.79, y = -1096.58, z = 26.42},
            price = 750000,
            type = "dealership"
        },
        {
            id = "renault_porto", 
            name = "Renault Porto",
            coords = {x = -1255.6, y = -361.16, z = 36.91},
            price = 650000,
            type = "dealership"
        },
        {
            id = "avis_aeroporto",
            name = "Avis Aeroporto Lisboa",
            coords = {x = -1037.5, y = -2893.6, z = 13.9},
            price = 450000,
            type = "rental_company"
        },
        {
            id = "logistica_norte",
            name = "Centro Logístico do Norte", 
            coords = {x = -1800.0, y = -1200.0, z = 15.0},
            price = 1500000,
            type = "logistics_company"
        },
        {
            id = "taxi_central_lisboa",
            name = "Central de Táxis Lisboa",
            coords = {x = -234.5, y = -867.2, z = 30.5},
            price = 950000,
            type = "transport_company"
        }
    }
    
    -- Create interaction zones for available businesses
    for _, business in ipairs(availableBusinesses) do
        -- Create "For Sale" prop
        local prop = CreateObject(GetHashKey("prop_forsale_dyn_01"), business.coords.x, business.coords.y, business.coords.z, false, true, true)
        FreezeEntityPosition(prop, true)
        
        -- Create interaction zone
        exports['qb-target']:AddTargetEntity(prop, {
            options = {
                {
                    icon = 'fas fa-building',
                    label = string.format('Comprar %s - €%.2f', business.name, business.price),
                    action = function()
                        OpenBusinessPurchaseMenu(business)
                    end
                },
                {
                    icon = 'fas fa-info-circle',
                    label = 'Informações da Empresa',
                    action = function()
                        ShowBusinessInfo(business)
                    end
                }
            },
            distance = 3.0
        })
        
        -- Create blip
        local blip = AddBlipForCoord(business.coords.x, business.coords.y, business.coords.z)
        SetBlipSprite(blip, 374) -- "For Sale" icon
        SetBlipColour(blip, 2) -- Green
        SetBlipScale(blip, 0.8)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("🏢 " .. business.name .. " - À Venda")
        EndTextCommandSetBlipName(blip)
    end
end)

-- Business purchase menu
function OpenBusinessPurchaseMenu(business)
    local menu = {
        {
            header = "🏢 " .. business.name,
            txt = "Investimento: €" .. business.price,
            isMenuHeader = true
        }
    }
    
    -- Business type info
    local typeInfo = {
        dealership = "Stand de Automóveis\nVenda de carros novos e usados\nNecessita stock e funcionários",
        rental_company = "Empresa de Rent-a-Car\nAluguer de veículos\nFrota própria necessária",
        logistics_company = "Empresa de Logística\nTransporte de mercadorias\nCamiões especializados",
        transport_company = "Empresa de Transportes\nServiços de táxi/Uber\nMotoristas próprios"
    }
    
    table.insert(menu, {
        header = "📋 Tipo de Negócio",
        txt = typeInfo[business.type] or "Informação não disponível",
        isMenuHeader = true
    })
    
    table.insert(menu, {
        header = "💰 Comprar Empresa",
        txt = string.format("Investimento: €%.2f\nReceita estimada: €%.2f/mês", business.price, business.price * 0.08),
        params = {
            event = "pt-business:confirmPurchase",
            args = {businessId = business.id}
        }
    })
    
    table.insert(menu, {
        header = "💳 Financiamento Bancário",
        txt = "Entrada de 30% + financiamento\nJuros: 4.5% ao ano",
        params = {
            event = "pt-business:requestFinancing",
            args = {businessId = business.id}
        }
    })
    
    table.insert(menu, {
        header = "⬅️ Cancelar",
        params = {
            event = "qb-menu:client:closeMenu"
        }
    })
    
    exports['qb-menu']:openMenu(menu)
end

-- Show business information
function ShowBusinessInfo(business)
    local info = exports['qb-input']:ShowInput({
        header = "🏢 " .. business.name,
        submitText = "Fechar",
        inputs = {
            {
                text = "Tipo: " .. business.type,
                name = "type",
                type = "text",
                isRequired = false
            },
            {
                text = string.format("Preço: €%.2f", business.price),
                name = "price",
                type = "text",
                isRequired = false
            },
            {
                text = "ROI estimado: 8-12% anual",
                name = "roi",
                type = "text",
                isRequired = false
            },
            {
                text = "Funcionários necessários: 3-15",
                name = "employees",
                type = "text",
                isRequired = false
            }
        }
    })
end

-- Confirm business purchase
RegisterNetEvent('pt-business:confirmPurchase', function(data)
    local confirm = exports['qb-input']:ShowInput({
        header = "Confirmar Compra",
        submitText = "Comprar",
        inputs = {
            {
                text = "Esta operação é irreversível",
                name = "warning",
                type = "text",
                isRequired = false,
                default = "Tem a certeza que quer comprar?"
            },
            {
                text = "Digite 'CONFIRMO' para continuar",
                name = "confirm",
                type = "text",
                isRequired = true
            }
        }
    })
    
    if confirm and confirm.confirm == "CONFIRMO" then
        TriggerServerEvent('pt-business:purchaseBusiness', data.businessId)
        exports['qb-menu']:closeMenu()
    end
end)

-- Business management menu (for owned businesses)
function OpenBusinessManagementMenu(businessId)
    currentBusiness = businessId
    local business = ownedBusinesses[businessId]
    
    if not business then
        QBCore.Functions.Notify("❌ Empresa não encontrada!", "error")
        return
    end
    
    local menu = {
        {
            header = "🏢 Gestão Empresarial",
            txt = business.name or "Sua Empresa",
            isMenuHeader = true
        },
        {
            header = "📊 Dashboard",
            txt = "Ver estatísticas e performance",
            params = {
                event = "pt-business:showDashboard",
                args = {businessId = businessId}
            }
        }
    }
    
    -- Type-specific options
    if business.type == "dealership" then
        table.insert(menu, {
            header = "🚗 Gerir Stock",
            txt = "Encomendar veículos e definir preços",
            params = {
                event = "pt-business:manageInventory",
                args = {businessId = businessId}
            }
        })
    elseif business.type == "logistics_company" then
        table.insert(menu, {
            header = "🚛 Entregas Pendentes",
            txt = "Ver e aceitar trabalhos de logística",
            params = {
                event = "pt-business:viewDeliveries",
                args = {businessId = businessId}
            }
        })
    end
    
    table.insert(menu, {
        header = "👥 Funcionários",
        txt = "Contratar e gerir funcionários",
        params = {
            event = "pt-business:manageEmployees",
            args = {businessId = businessId}
        }
    })
    
    table.insert(menu, {
        header = "💰 Finanças",
        txt = "Ver receitas, custos e lucros",
        params = {
            event = "pt-business:showFinances",
            args = {businessId = businessId}
        }
    })
    
    table.insert(menu, {
        header = "⬅️ Fechar",
        params = {
            event = "qb-menu:client:closeMenu"
        }
    })
    
    exports['qb-menu']:openMenu(menu)
end

-- Inventory management for dealerships
RegisterNetEvent('pt-business:manageInventory', function(data)
    exports['qb-menu']:closeMenu()
    
    local menu = {
        {
            header = "🚗 Gestão de Stock",
            txt = "Encomendar e gerir veículos",
            isMenuHeader = true
        },
        {
            header = "📦 Encomendar Veículos",
            txt = "Fazer nova encomenda à fábrica",
            params = {
                event = "pt-business:orderVehicles",
                args = {businessId = data.businessId}
            }
        },
        {
            header = "💰 Definir Preços",
            txt = "Alterar preços de venda",
            params = {
                event = "pt-business:setPrices",
                args = {businessId = data.businessId}
            }
        },
        {
            header = "📋 Ver Stock Atual",
            txt = "Listar veículos disponíveis",
            params = {
                event = "pt-business:viewStock",
                args = {businessId = data.businessId}
            }
        },
        {
            header = "⬅️ Voltar",
            params = {
                event = "pt-business:openManagement",
                args = {businessId = data.businessId}
            }
        }
    }
    
    exports['qb-menu']:openMenu(menu)
end)

-- Order vehicles interface
RegisterNetEvent('pt-business:orderVehicles', function(data)
    exports['qb-menu']:closeMenu()
    
    -- Show available vehicles to order
    local vehicleOptions = {
        {model = "blista", name = "Renault Clio", price = 11100},
        {model = "asea", name = "VW Golf", price = 15000},
        {model = "premier", name = "Toyota Corolla", price = 16800},
        {model = "washington", name = "SEAT Leon", price = 13200},
        {model = "oracle", name = "BMW Série 3", price = 27000},
        {model = "cognoscenti", name = "Mercedes Classe E", price = 33000}
    }
    
    local menu = {
        {
            header = "📦 Encomendar Veículos",
            txt = "Selecione os veículos para encomendar",
            isMenuHeader = true
        }
    }
    
    for _, vehicle in ipairs(vehicleOptions) do
        table.insert(menu, {
            header = vehicle.name,
            txt = string.format("Preço grossista: €%.2f\nEntrega: 2-5 dias", vehicle.price),
            params = {
                event = "pt-business:selectVehicleQuantity",
                args = {
                    businessId = data.businessId,
                    vehicle = vehicle
                }
            }
        })
    end
    
    table.insert(menu, {
        header = "⬅️ Voltar",
        params = {
            event = "pt-business:manageInventory",
            args = {businessId = data.businessId}
        }
    })
    
    exports['qb-menu']:openMenu(menu)
end)

-- Select vehicle quantity
RegisterNetEvent('pt-business:selectVehicleQuantity', function(data)
    exports['qb-menu']:closeMenu()
    
    local input = exports['qb-input']:ShowInput({
        header = "Encomendar " .. data.vehicle.name,
        submitText = "Encomendar",
        inputs = {
            {
                text = string.format("Preço unitário: €%.2f", data.vehicle.price),
                name = "price",
                type = "text",
                isRequired = false
            },
            {
                text = "Quantidade a encomendar",
                name = "quantity",
                type = "number",
                isRequired = true,
                default = 1
            }
        }
    })
    
    if input and input.quantity then
        local quantity = tonumber(input.quantity)
        if quantity and quantity > 0 and quantity <= 20 then
            local total = data.vehicle.price * quantity
            
            -- Confirm order
            local confirm = exports['qb-input']:ShowInput({
                header = "Confirmar Encomenda",
                submitText = "Confirmar",
                inputs = {
                    {
                        text = string.format("%d x %s", quantity, data.vehicle.name),
                        name = "summary",
                        type = "text",
                        isRequired = false
                    },
                    {
                        text = string.format("Total: €%.2f", total),
                        name = "total",
                        type = "text",
                        isRequired = false
                    },
                    {
                        text = "Confirmar encomenda? (sim/não)",
                        name = "confirm",
                        type = "text",
                        isRequired = true
                    }
                }
            })
            
            if confirm and confirm.confirm and confirm.confirm:lower() == "sim" then
                -- Send order to server
                TriggerServerEvent('pt-business:orderVehicles', data.businessId, {
                    {model = data.vehicle.model, quantity = quantity}
                })
            end
        else
            QBCore.Functions.Notify("❌ Quantidade inválida! (1-20)", "error")
        end
    end
end)

-- Employee management
RegisterNetEvent('pt-business:manageEmployees', function(data)
    exports['qb-menu']:closeMenu()
    
    local menu = {
        {
            header = "👥 Gestão de Funcionários",
            txt = "Contratar e gerir funcionários",
            isMenuHeader = true
        },
        {
            header = "➕ Contratar Funcionário",
            txt = "Adicionar novo membro à equipa",
            params = {
                event = "pt-business:hireEmployee",
                args = {businessId = data.businessId}
            }
        },
        {
            header = "📋 Lista de Funcionários",
            txt = "Ver funcionários atuais",
            params = {
                event = "pt-business:listEmployees",
                args = {businessId = data.businessId}
            }
        },
        {
            header = "💰 Definir Salários",
            txt = "Alterar salários dos funcionários",
            params = {
                event = "pt-business:setSalaries",
                args = {businessId = data.businessId}
            }
        },
        {
            header = "⬅️ Voltar",
            params = {
                event = "pt-business:openManagement",
                args = {businessId = data.businessId}
            }
        }
    }
    
    exports['qb-menu']:openMenu(menu)
end)

-- New delivery job notification (for logistics companies)
RegisterNetEvent('pt-business:newDeliveryJob', function(data)
    PlaySoundFrontend(-1, "Menu_Accept", "Phone_SoundSet_Default", 1)
    
    local alert = exports['qb-input']:ShowInput({
        header = "🚛 Novo Trabalho de Logística",
        submitText = "Aceitar",
        inputs = {
            {
                text = "Recolha: " .. data.pickup,
                name = "pickup",
                type = "text",
                isRequired = false
            },
            {
                text = "Entrega: " .. data.delivery,
                name = "delivery",
                type = "text",
                isRequired = false
            },
            {
                text = string.format("Pagamento: €%.2f", data.payment),
                name = "payment",
                type = "text",
                isRequired = false
            },
            {
                text = "Aceitar trabalho? (sim/não)",
                name = "accept",
                type = "text",
                isRequired = true
            }
        }
    })
    
    if alert and alert.accept and alert.accept:lower() == "sim" then
        TriggerServerEvent('pt-business:acceptDeliveryJob', data.route_id)
        QBCore.Functions.Notify("✅ Trabalho aceite! Dirija-se ao ponto de recolha.", "success")
        
        -- Set GPS to pickup location
        -- SetNewWaypoint(data.pickup_coords.x, data.pickup_coords.y)
    end
end)

-- Commands for business management
RegisterCommand('business', function()
    if #ownedBusinesses > 0 then
        local menu = {
            {
                header = "🏢 As Suas Empresas",
                txt = "Selecione uma empresa para gerir",
                isMenuHeader = true
            }
        }
        
        for businessId, business in pairs(ownedBusinesses) do
            table.insert(menu, {
                header = business.name or "Empresa",
                txt = string.format("Tipo: %s\nLucro mensal: €%.2f", business.type, business.monthly_profit or 0),
                params = {
                    event = "pt-business:openManagement",
                    args = {businessId = businessId}
                }
            })
        end
        
        table.insert(menu, {
            header = "⬅️ Fechar",
            params = {
                event = "qb-menu:client:closeMenu"
            }
        })
        
        exports['qb-menu']:openMenu(menu)
    else
        QBCore.Functions.Notify("❌ Não tem empresas!", "error")
    end
end, false)

-- Navigation events
RegisterNetEvent('pt-business:openManagement', function(data)
    OpenBusinessManagementMenu(data.businessId)
end)

-- Player data updates
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    PlayerData = QBCore.Functions.GetPlayerData()
    QBCore.Functions.TriggerCallback('pt-business:getOwnedBusinesses', function(businesses)
        ownedBusinesses = businesses
    end)
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    PlayerData = {}
    ownedBusinesses = {}
end)

RegisterNetEvent('QBCore:Player:SetPlayerData', function(val)
    PlayerData = val
end)
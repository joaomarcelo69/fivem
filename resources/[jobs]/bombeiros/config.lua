BombeirosConfig = {
    radioChannel = 'Canal 7',
    armour = 50,
    equipment = {
        { weapon = 'WEAPON_FIREEXTINGUISHER', ammo = 4000 },
        { weapon = 'WEAPON_FLASHLIGHT', ammo = 1 }
    },
    defaultVehicle = 'urbano',
    vehicles = {
        urbano = {
            label = 'VLCI Urbano',
            model = 'firetruk',
            spawn = vector4(215.85, -1636.12, 29.7, 140.0),
            platePrefix = 'BOM',
            colours = { primary = 27, secondary = 27 },
            extras = { [1] = true, [2] = false, [3] = true }
        },
        escada = {
            label = 'Auto-escada Magirus',
            model = 'firetruk',
            spawn = vector4(209.64, -1632.41, 29.7, 320.0),
            platePrefix = 'ESC',
            colours = { primary = 27, secondary = 0 },
            extras = { [1] = false, [2] = true, [3] = true }
        },
        florestal = {
            label = 'VFCI Florestal',
            model = 'brushfire',
            spawn = vector4(205.18, -1647.32, 29.8, 140.0),
            platePrefix = 'VFC',
            colours = { primary = 30, secondary = 30 },
            extras = { [1] = true }
        },
        resgate = {
            label = 'ARES Resgate',
            model = 'ambulance',
            spawn = vector4(200.21, -1650.85, 29.8, 140.0),
            platePrefix = 'RSQ',
            colours = { primary = 111, secondary = 111 }
        }
    },
    uniform = {
        male = {
            tshirt = { drawable = 15, texture = 0 },
            torso = { drawable = 48, texture = 3 },
            legs = { drawable = 36, texture = 0 },
            shoes = { drawable = 25, texture = 0 },
            accessory = { drawable = 0, texture = 0 },
            hat = { drawable = 64, texture = 0 }
        },
        female = {
            tshirt = { drawable = 14, texture = 0 },
            torso = { drawable = 49, texture = 3 },
            legs = { drawable = 35, texture = 0 },
            shoes = { drawable = 24, texture = 0 },
            accessory = { drawable = 0, texture = 0 },
            hat = { drawable = 121, texture = 1 }
        }
    },
    hydrants = {
        vector3(205.92, -1647.93, 29.8),
        vector3(-633.62, -124.77, 38.01),
        vector3(1213.43, -1464.21, 34.85)
    },
    incidentRadius = 25.0,
    autoIncidents = {
        enabled = true,
        minInterval = 600000, -- 10 minutos
        maxInterval = 900000, -- 15 minutos
        probability = 0.65
    },
    incidentLocations = {
        urbano = {
            {
                label = 'Incêndio em prédio residencial | Benfica',
                description = 'Fogo em apartamento com propagação para a escada comum.',
                coords = vector3(-1341.12, -759.56, 22.43),
                sprite = 436,
                colour = 1
            },
            {
                label = 'Fogo industrial | Zona do Porto de Lisboa',
                description = 'Material inflamável em armazém portuário em chamas.',
                coords = vector3(960.28, -3002.46, 5.9),
                sprite = 436,
                colour = 1
            },
            {
                label = 'Viatura incendiada | A1 Sacavém',
                description = 'Veículo ligeiro em chamas na berma. Possível propagação.',
                coords = vector3(2022.67, 492.35, 171.07),
                sprite = 436,
                colour = 1
            }
        },
        florestal = {
            {
                label = 'Incêndio florestal | Mafra',
                description = 'Linha de fogo ativa em zona de pinhal.',
                coords = vector3(-997.23, 4695.12, 258.03),
                sprite = 661,
                colour = 25
            },
            {
                label = 'Queimada descontrolada | Serra da Arrábida',
                description = 'Queimada agrícola saiu do perímetro e alastra pelo mato.',
                coords = vector3(-1605.82, -969.94, 13.02),
                sprite = 661,
                colour = 25
            }
        }
    }
}

LimpezaConfig = {
    allowedJobs = { 'lixeiro', 'limpezas' },
    depot = {
        start = vector3(-321.82, -1521.77, 27.54),
        returnPoint = vector3(-333.24, -1516.30, 27.54),
        vehicle = {
            model = 'trash2',
            spawn = vector4(-333.10, -1525.20, 27.54, 90.0),
            platePrefix = 'LIMP'
        },
        fleet = {
            {
                id = 'rsu',
                label = 'Camião de Recolha RSU',
                model = 'trash2',
                spawn = vector4(-333.10, -1525.20, 27.54, 90.0),
                platePrefix = 'RSU',
                jobs = { 'lixeiro' },
                colours = { primary = 53, secondary = 111 },
                extras = { [1] = true, [2] = false }
            },
            {
                id = 'seletiva',
                label = 'Recolha Seletiva Multimaterial',
                model = 'trash',
                spawn = vector4(-327.48, -1524.32, 27.54, 90.0),
                platePrefix = 'REC',
                jobs = { 'lixeiro', 'limpezas' },
                colours = { primary = 42, secondary = 42 },
                livery = 1
            },
            {
                id = 'varredoura',
                label = 'Varredoura Urbana Ecológica',
                model = 'utillitruck3',
                spawn = vector4(-321.95, -1523.61, 27.54, 90.0),
                platePrefix = 'VARR',
                jobs = { 'limpezas' },
                colours = { primary = 55, secondary = 120 },
                extras = { [1] = true, [2] = true, [7] = true }
            }
        }
    },
    rewardPerBin = 45,
    completionBonus = 260,
    pickupTime = 4500,
    routes = {
        baixa = {
            label = 'Baixa Lisboeta',
            bins = {
                vector3(-424.12, -1683.54, 19.03),
                vector3(-114.56, -1681.44, 29.30),
                vector3(139.41, -1468.62, 29.35),
                vector3(264.55, -1256.82, 29.15),
                vector3(365.22, -1072.18, 29.41)
            }
        },
        oriente = {
            label = 'Parque das Nações',
            bins = {
                vector3(1162.32, -325.43, 69.21),
                vector3(1291.44, -585.28, 71.74),
                vector3(1389.62, -700.14, 67.94),
                vector3(1211.57, -729.82, 60.95),
                vector3(1072.11, -782.45, 58.27)
            }
        },
        cascais = {
            label = 'Orla de Cascais',
            bins = {
                vector3(-1561.42, -908.54, 10.16),
                vector3(-1698.22, -785.91, 10.42),
                vector3(-1824.33, -628.18, 11.24),
                vector3(-1994.45, -495.83, 11.18),
                vector3(-2132.77, -374.51, 12.37)
            }
        }
    }
}

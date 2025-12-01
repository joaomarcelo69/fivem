ComboiosConfig = {
    allowedJobs = { 'comboios' },
    depot = {
        clockIn = vector3(-613.12, -1612.45, 33.01),
        yard = vector4(-618.75, -1618.32, 33.01, 128.0)
    },
    defaultCruiseSpeed = 13.5,
    defaultDwellSeconds = 10,
    reward = {
        base = 700,
        perStop = 160,
        completionBonus = 420
    },
    lines = {
        linha_norte = {
            label = 'Linha do Norte',
            model = 'freight',
            missionType = 0,
            cruiseSpeed = 14.0,
            spawn = vector4(-619.11, -1616.45, 33.01, 128.0),
            stops = {
                { label = 'Estação Central', coords = vector3(-618.12, -1605.92, 33.01), dwellSeconds = 12 },
                { label = 'Porto de Carga', coords = vector3(-386.21, -2783.51, 6.00) },
                { label = 'Altitude Interior', coords = vector3(1710.62, 6416.87, 35.04) },
                { label = 'Terminal de Paleto', coords = vector3(-222.55, 6223.35, 31.49), dwellSeconds = 14 }
            }
        },
        linha_urbana = {
            label = 'Linha Urbana',
            model = 'metrotrain',
            missionType = 24,
            cruiseSpeed = 11.5,
            spawn = vector4(-529.11, -1286.73, 26.90, 207.0),
            stops = {
                { label = 'Baixa', coords = vector3(-550.61, -1287.97, 26.90) },
                { label = 'Meadowbrook', coords = vector3(-1109.44, -2720.93, -7.41) },
                { label = 'Rockford', coords = vector3(-548.25, -676.95, 33.10) },
                { label = 'Universidade', coords = vector3(2724.91, 1572.92, 45.60), dwellSeconds = 9 }
            }
        },
        linha_turistica = {
            label = 'Linha Turística Atlântica',
            model = 'freight',
            missionType = 2,
            cruiseSpeed = 12.0,
            spawn = vector4(-337.48, -1345.15, 31.31, 120.0),
            stops = {
                { label = 'Docas de Santos', coords = vector3(-373.14, -1283.51, 31.31) },
                { label = 'Linha Litoral', coords = vector3(286.51, 1454.09, 46.51), dwellSeconds = 11 },
                { label = 'Estação de Grapeseed', coords = vector3(2566.62, 294.74, 108.73) },
                { label = 'Miradouro Palomino', coords = vector3(2533.47, 6597.77, 52.88), dwellSeconds = 12 }
            }
        }
    }
}

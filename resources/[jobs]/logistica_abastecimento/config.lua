LogisticaConfig = {
    depot = {
        pickup = vector3(1201.75, -3232.54, 5.80),
        dropoff = vector3(1208.32, -3249.31, 5.74),
        vehicle = {
            model = 'mule3',
            spawn = vector4(1200.52, -3247.55, 5.78, 90.0),
            platePrefix = 'LOG'
        }
    },
    allowedJobs = { 'camionista' },
    loadingTime = 6000,
    unloadingTime = 6500,
    reward = {
        base = 620,
        perCrate = 14
    },
    deliveries = {
        mercado_baixa = {
            shopId = 'mercado_baixa',
            label = 'Mercado Tradicional da Baixa',
            location = vector3(25.75, -1346.45, 29.5),
            manifest = {
                agua_luso = { min = 20, max = 40 },
                sandes_francesinha = { min = 10, max = 25 },
                cafe_bica = { min = 15, max = 30 }
            }
        },
        pastelaria_belem = {
            shopId = 'pastelaria_belem',
            label = 'Pastéis de Belém',
            location = vector3(-1203.65, -892.12, 13.98),
            manifest = {
                pastel_nata = { min = 30, max = 55 },
                galao = { min = 15, max = 30 },
                sumo_laranja = { min = 12, max = 24 }
            }
        },
        loja_telemoveis = {
            shopId = 'loja_telemoveis',
            label = 'Loja NOS | Colombo',
            location = vector3(-1155.21, -1423.54, 4.96),
            manifest = {
                smartphone_5g = { min = 5, max = 10 },
                tablet_empresarial = { min = 4, max = 8 },
                router_fibra = { min = 8, max = 16 }
            }
        }
    }
}

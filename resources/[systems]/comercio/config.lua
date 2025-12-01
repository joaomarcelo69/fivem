CommerceConfig = {
    SalesTax = 0.13,
    MunicipalRate = 0.02,
    Shops = {
        mercado_baixa = {
            label = 'Mercado Tradicional da Baixa',
            type = 'mercearia',
            location = vector3(25.75, -1346.45, 29.5),
            items = {
                agua_luso = { price = 3, stock = 120, maxStock = 180 },
                sandes_francesinha = { price = 8, stock = 60, maxStock = 90 },
                cafe_bica = { price = 4, stock = 80, maxStock = 120 }
            }
        },
        pastelaria_belem = {
            label = 'Pastéis de Belém',
            type = 'pastelaria',
            location = vector3(-1203.65, -892.12, 13.98),
            items = {
                pastel_nata = { price = 5, stock = 90, maxStock = 150 },
                galao = { price = 4, stock = 70, maxStock = 110 },
                sumo_laranja = { price = 6, stock = 60, maxStock = 90 }
            }
        },
        loja_telemoveis = {
            label = 'Loja NOS | Colombo',
            type = 'tecnologia',
            location = vector3(-1155.21, -1423.54, 4.96),
            items = {
                smartphone_5g = { price = 650, stock = 25, maxStock = 40 },
                tablet_empresarial = { price = 520, stock = 15, maxStock = 30 },
                router_fibra = { price = 180, stock = 30, maxStock = 50 }
            }
        }
    }
}

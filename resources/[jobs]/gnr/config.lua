GNRConfig = {
    radioChannel = 'Canal 4',
    armour = 85,
    dutyWeapons = {
        { weapon = 'WEAPON_CARBINERIFLE', ammo = 180 },
        { weapon = 'WEAPON_STUNGUN', ammo = 40 }
    },
    vehicle = {
        model = 'riot',
        spawn = vector4(-447.92, 5996.64, 31.34, 46.0),
        platePrefix = 'GNR'
    },
    uniform = {
        male = {
            tshirt = { drawable = 58, texture = 1 },
            torso = { drawable = 55, texture = 2 },
            legs = { drawable = 35, texture = 1 },
            shoes = { drawable = 25, texture = 0 },
            accessory = { drawable = 0, texture = 0 },
            hat = { drawable = 44, texture = 0 }
        },
        female = {
            tshirt = { drawable = 15, texture = 1 },
            torso = { drawable = 48, texture = 2 },
            legs = { drawable = 34, texture = 1 },
            shoes = { drawable = 24, texture = 0 },
            accessory = { drawable = 0, texture = 0 },
            hat = { drawable = 121, texture = 0 }
        }
    },
    patrolZones = {
        serra_sintra = {
            label = 'Serra de Sintra',
            coords = vector3(-1814.56, 4693.13, 57.03),
            radius = 280.0
        },
        alto_minho = {
            label = 'Alto Minho Rural',
            coords = vector3(-275.64, 6313.12, 32.44),
            radius = 320.0
        },
        alentejo = {
            label = 'Patrulha Alentejana',
            coords = vector3(1844.15, 4610.28, 36.78),
            radius = 260.0
        }
    },
    roadblockProps = {
        'prop_roadcone02a',
        'prop_mp_barrier_02b',
        'prop_barrier_work06a'
    }
}

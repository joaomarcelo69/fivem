AmbientePTConfig = {
    announcements = {
        intervalMinutes = 7,
        messages = {
            '📻 Rádio do bairro: trânsito lento na Ponte 25 de Abril, evite horas de ponta!',
            '🥖 Feirante: broa de Avintes e caldo verde quentinho na praça do mercado.',
            '🚋 Electricos históricos em circulação. Dê prioridade às paragens e respeite os carris.',
            '🏖️ Bandeira verde em Carcavelos e Matosinhos. Aproveite o surf mas respeite os nadadores-salvadores.',
            '🎺 Ensaios das marchas populares a começar — passe pelo largo para ouvir o hino do bairro.',
            '🚇 Metro do Porto com reforço noturno para eventos. Valide o Andante antes de embarcar.'
        }
    },
    hotspots = {
        {
            id = 'pastelaria_belem',
            label = 'Pastelaria de Belém',
            coords = vector3(-652.59, -1250.01, 11.90),
            radius = 2.5,
            markerColor = { 235, 185, 64 },
            prompt = 'Provar um doce conventual (E)',
            reward = {
                item = 'pastel_nata',
                count = 2,
                metadata = { confeitaria = 'Belém' }
            },
            extra = {
                item = 'galao',
                count = 1,
                metadata = { leite = 'Meio gordo' }
            },
            cooldownSeconds = 480,
            animation = { dict = 'amb@world_human_drinking@coffee@male@idle_a', name = 'idle_c' }
        },
        {
            id = 'fonte_luso',
            label = 'Fonte do Luso',
            coords = vector3(1848.82, 3692.54, 34.27),
            radius = 2.8,
            markerColor = { 93, 188, 210 },
            prompt = 'Encher uma garrafa de água (E)',
            reward = {
                item = 'agua_luso',
                count = 1,
                metadata = { origem = 'Serra do Buçaco' }
            },
            cooldownSeconds = 300,
            animation = { dict = 'amb@world_human_drinking@coffee@male@idle_a', name = 'idle_c' }
        },
        {
            id = 'tasca_francesinha',
            label = 'Tasca da Francesinha',
            coords = vector3(-1193.42, -892.26, 13.99),
            radius = 2.7,
            markerColor = { 200, 75, 64 },
            prompt = 'Pedir uma francesinha reforçada (E)',
            reward = {
                item = 'sandes_francesinha',
                count = 1,
                metadata = { picante = 'Molho da casa' }
            },
            extra = {
                item = 'sumo_laranja',
                count = 1,
                metadata = { origem = 'Algarve' }
            },
            cooldownSeconds = 600,
            animation = { dict = 'amb@prop_human_bbq@male@base', name = 'base' }
        }
    }
}

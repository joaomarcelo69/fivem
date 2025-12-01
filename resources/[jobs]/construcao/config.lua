ConstrucaoConfig = {
    allowedJobs = { 'construcao' },
    yard = {
        duty = vector3(-152.21, -942.48, 29.27),
        plans = vector3(-153.62, -944.82, 29.27),
        storage = vector3(-145.33, -945.02, 29.64),
        prefab = vector3(-142.14, -949.31, 29.36),
        finishing = vector3(-140.21, -955.48, 29.36)
    },
    npc = {
        model = 's_m_m_cnstruc_01',
        coords = vector4(-152.98, -943.52, 29.27, 18.0)
    },
    equipment = {
        {
            id = 'betoneira',
            label = 'Betoneira MAN TGS',
            model = 'mixer',
            spawn = vector4(-146.05, -939.62, 29.19, 69.9),
            platePrefix = 'OBRA',
            jobs = { 'construcao' },
            colours = { primary = 47, secondary = 47 }
        },
        {
            id = 'guindaste',
            label = 'Plataforma Elevatória Haulotte',
            model = 'utillitruck2',
            spawn = vector4(-149.41, -936.11, 29.21, 160.0),
            platePrefix = 'OBRA',
            jobs = { 'construcao', 'arquitetura' },
            extras = { [1] = true, [2] = false }
        },
        {
            id = 'pickup',
            label = 'Pickup de Fiscalização',
            model = 'bobcatxl',
            spawn = vector4(-155.12, -939.83, 29.27, 160.0),
            platePrefix = 'FISC',
            jobs = { 'construcao', 'arquitetura' }
        },
        {
            id = 'escavadora',
            label = 'Escavadora Hidráulica Doosan DX235',
            model = 'bulldozer',
            spawn = vector4(-158.42, -936.28, 29.27, 70.0),
            platePrefix = 'OBRA',
            jobs = { 'construcao' },
            colours = { primary = 39, secondary = 39 }
        },
        {
            id = 'basculante',
            label = 'Camiao Basculante Mercedes Arocs',
            model = 'tiptruck',
            spawn = vector4(-162.84, -941.22, 29.04, 70.0),
            platePrefix = 'OBRA',
            jobs = { 'construcao' },
            colours = { primary = 28, secondary = 28 }
        },
        {
            id = 'telehandler',
            label = 'Manipulador Telescópico Manitou MRT2470',
            model = 'handler',
            spawn = vector4(-150.72, -948.32, 29.13, 250.0),
            platePrefix = 'OBRA',
            jobs = { 'construcao', 'camionista' },
            colours = { primary = 42, secondary = 42 },
            extras = { [1] = false }
        }
    },
    rewards = {
        stage = 140,
        completion = 360
    },
    projects = {
        reforco_torre = {
            label = 'Reforço estrutural | Parque das Nações',
            basePay = 1020,
            steps = {
                {
                    id = 'briefing',
                    label = 'Rever planos com o engenheiro residente',
                    help = 'analisar os desenhos executivos',
                    coords = vector3(-153.54, -944.78, 29.27),
                    scenario = 'WORLD_HUMAN_CLIPBOARD',
                    duration = 6500
                },
                {
                    id = 'armacoes',
                    label = 'Montar armações metálicas',
                    help = 'montar armações metálicas',
                    coords = vector3(-141.02, -949.44, 29.36),
                    scenario = 'WORLD_HUMAN_HAMMERING',
                    duration = 7800
                },
                {
                    id = 'betonagem',
                    label = 'Betonar pilares centrais',
                    help = 'betonar os pilares centrais',
                    coords = vector3(-136.44, -952.67, 29.20),
                    scenario = 'WORLD_HUMAN_CONST_DRILL',
                    duration = 8200,
                    requiresVehicle = 'betoneira',
                    payoutBonus = 160
                },
                {
                    id = 'inspecao',
                    label = 'Inspecionar acabamentos e limpeza',
                    help = 'inspecionar a área e limpar resíduos',
                    coords = vector3(-142.18, -956.22, 29.36),
                    scenario = 'WORLD_HUMAN_CLIPBOARD',
                    duration = 6000,
                    payoutBonus = 110
                }
            }
        },
        campus_tecnologico = {
            label = 'Montagem de campus tecnológico',
            basePay = 960,
            steps = {
                {
                    id = 'prefab',
                    label = 'Descarregar módulos pré-fabricados',
                    help = 'descarregar módulos da viatura',
                    coords = vector3(-145.08, -944.95, 29.64),
                    scenario = 'WORLD_HUMAN_CONST_DRILL',
                    duration = 7200,
                    requiresVehicle = 'telehandler'
                },
                {
                    id = 'ligacoes',
                    label = 'Conectar infraestruturas elétricas',
                    help = 'realizar ligações elétricas provisórias',
                    coords = vector3(-140.74, -948.66, 29.36),
                    scenario = 'WORLD_HUMAN_WELDING',
                    duration = 7600
                },
                {
                    id = 'isolamento',
                    label = 'Aplicar isolamento térmico',
                    help = 'aplicar isolamento térmico nos painéis',
                    coords = vector3(-137.11, -951.74, 29.20),
                    scenario = 'WORLD_HUMAN_GARDENER_PLANT',
                    duration = 7300
                },
                {
                    id = 'auditoria',
                    label = 'Auditar segurança do estaleiro',
                    help = 'preencher relatório de segurança',
                    coords = vector3(-152.91, -944.43, 29.27),
                    scenario = 'WORLD_HUMAN_CLIPBOARD',
                    duration = 6200,
                    payoutBonus = 140
                }
            }
        },
        reabilitacao_baixa = {
            label = 'Reabilitação de fachada histórica',
            basePay = 880,
            steps = {
                {
                    id = 'cintos',
                    label = 'Instalar cintos de segurança em andaimes',
                    help = 'colocar cintos de segurança certificados',
                    coords = vector3(-152.18, -942.51, 29.27),
                    scenario = 'WORLD_HUMAN_CLIPBOARD',
                    duration = 6000
                },
                {
                    id = 'limpeza_fachada',
                    label = 'Limpar fachada com jato de água',
                    help = 'operar a bomba de água',
                    coords = vector3(-142.56, -950.82, 29.36),
                    scenario = 'WORLD_HUMAN_GARDENER_LEAF_BLOWER',
                    duration = 7800
                },
                {
                    id = 'revestimentos',
                    label = 'Aplicar novos revestimentos',
                    help = 'aplicar revestimentos minerais',
                    coords = vector3(-138.62, -954.08, 29.36),
                    scenario = 'WORLD_HUMAN_HAMMERING',
                    duration = 7600
                },
                {
                    id = 'relatorio',
                    label = 'Submeter relatório à fiscalização',
                    help = 'submeter relatório completo',
                    coords = vector3(-152.96, -945.82, 29.27),
                    scenario = 'WORLD_HUMAN_CLIPBOARD',
                    duration = 6400,
                    payoutBonus = 150
                }
            }
        },
        ampliacao_terminal = {
            label = 'Ampliação de terminal logístico de Leixões',
            basePay = 1120,
            steps = {
                {
                    id = 'escavacao',
                    label = 'Escavar a nova doca de carga',
                    help = 'operar a escavadora para criar o fosso',
                    coords = vector3(-276.62, -2507.63, 6.0),
                    scenario = 'WORLD_HUMAN_CONST_DRILL',
                    duration = 9000,
                    requiresVehicle = 'escavadora',
                    payoutBonus = 140
                },
                {
                    id = 'aterro',
                    label = 'Transportar entulho para vazadouro',
                    help = 'carregar o basculante e deslocar-se para a área designada',
                    coords = vector3(-312.13, -2455.82, 6.0),
                    scenario = 'WORLD_HUMAN_CONST_DRILL',
                    duration = 8600,
                    requiresVehicle = 'basculante'
                },
                {
                    id = 'montagem_estruturas',
                    label = 'Posicionar vigas pré-fabricadas',
                    help = 'utilizar o manipulador telescópico nas vigas',
                    coords = vector3(-325.44, -2519.26, 6.0),
                    scenario = 'WORLD_HUMAN_CONST_DRILL',
                    duration = 7800,
                    requiresVehicle = 'telehandler',
                    payoutBonus = 160
                },
                {
                    id = 'vistoria',
                    label = 'Vistoriar segurança e finalizar relatório',
                    help = 'preencher checklist de segurança marítima',
                    coords = vector3(-155.12, -943.85, 29.27),
                    scenario = 'WORLD_HUMAN_CLIPBOARD',
                    duration = 6200,
                    payoutBonus = 180
                }
            }
        }
    }
}

RPConfig = {
    Locale = 'pt',
    StartingMoney = 250,
    StartingBank = 1500,
    Characters = {
        maxSlots = 3,
        switchCooldown = 45,
        defaultSlot = 1
    },
    Controls = {
        Indicators = {
            left = 'LEFT',
            right = 'RIGHT',
            hazard = 'DOWN'
        }
    },
    UI = {
        StartMenu = {
            title = 'Lusitano Roleplay',
            subtitle = 'Portugal em cada detalhe.',
            tagline = 'Economia nacional, forças de segurança e carreiras civis completas.',
            background = 'gradient',
            accent = '#f6b73c',
            reopenKey = 'F1',
            highlights = {
                'Três personagens persistentes por conta.',
                'Economia com IRS, Segurança Social e juros bancários.',
                'PSP, GNR, Bombeiros, INEM e muitos empregos civis realistas.'
            },
            buttons = {
                {
                    id = 'enter',
                    label = 'Entrar na Cidade',
                    description = 'Inicie a sua sessão RP com o personagem ativo.',
                    action = 'enter',
                    emphasis = true
                },
                {
                    id = 'discord',
                    label = 'Comunidade Discord',
                    description = 'Junte-se ao nosso servidor para anúncios e suporte.',
                    action = 'copy',
                    value = 'https://discord.gg/lusitano'
                },
                {
                    id = 'regras',
                    label = 'Regras de Roleplay',
                    description = 'Revise as regras portuguesas antes de jogar.',
                    action = 'command',
                    value = '/regras'
                },
                {
                    id = 'ajuda',
                    label = 'Guia de Ajuda',
                    description = 'Consulte comandos úteis e contactos de emergência.',
                    action = 'command',
                    value = '/ajuda'
                }
            }
        }
    },
    Security = {
        AntiCheat = {
            enabled = true,
            kickOnFlag = true,
            kickMessage = 'Ligação terminada por comportamento suspeito (%s).',
            godmodeHealth = 200,
            speedThreshold = 16.0,
            weaponBlacklist = {
                'WEAPON_RAILGUN',
                'WEAPON_RAYMINIGUN',
                'WEAPON_HOMINGLAUNCHER'
            },
            explosionBlacklist = { 0, 1, 2, 4, 5, 34 },
            reportCooldown = 30,
            teleportDistance = 140.0,
            teleportGrace = 6,
            detectInvisible = true,
            noclipSpeed = 13.5,
            noclipHeight = 4.0,
            vehicleAcceleration = {
                enabled = true,
                maxDelta = 22.5
            },
            modelBlacklist = {
                'RHINO',
                'HYDRA',
                'LAZER',
                'JET',
                'APC'
            },
            monitorWeaponGive = true,
            blockClearTasks = true,
            blacklistedEvents = {
                'esx_ambulancejob:revive',
                'esx_policejob:handcuff'
            }
        }
    },
    Status = {
        hunger = {
            start = 80,
            tickMinutes = 5,
            step = -4,
            warning = 30
        },
        thirst = {
            start = 80,
            tickMinutes = 4,
            step = -5,
            warning = 30
        },
        stress = {
            start = 5,
            tickMinutes = 6,
            step = 2,
            warning = 70,
            warnWhenAbove = true
        }
    },
    Inventory = {
        maxWeight = 65.0,
        baseSlots = 36,
        defaultStack = 10,
        weightPrecision = 1,
        autoSort = true,
        Categories = {
            consumo = {
                label = 'Consumíveis',
                colour = '#2596be',
                description = 'Alimentos e bebidas prontos a consumir para manter fome e sede controladas.'
            },
            saude = {
                label = 'Saúde',
                colour = '#1f8f5f',
                description = 'Material clínico, medicação e kits de primeiros socorros.'
            },
            documentos = {
                label = 'Documentos',
                colour = '#c8860d',
                description = 'Cartões, autorizações e contratos pessoais intransferíveis.'
            },
            ferramentas = {
                label = 'Ferramentas',
                colour = '#d36135',
                description = 'Utensílios profissionais e equipamento técnico portátil.'
            },
            tecnologia = {
                label = 'Tecnologia',
                colour = '#7d57c2',
                description = 'Dispositivos electrónicos e acessórios conectados à rede.'
            }
        },
        Items = {
            agua_luso = {
                label = 'Garrafa de Água do Luso',
                description = 'Água mineral natural engarrafada em Portugal. Ideal para reidratação rápida.',
                weight = 0.45,
                stack = 6,
                category = 'consumo',
                icon = 'agua',
                quality = 100,
                consumable = true,
                effects = { thirst = 35 },
                metadata = {
                    origem = 'Serra do Buçaco',
                    lote = 'LUSO-2024'
                }
            },
            sandes_francesinha = {
                label = 'Sandes de Francesinha',
                description = 'Sandes artesanal inspirada na francesinha portuense, perfeita para recuperar energia.',
                weight = 0.75,
                stack = 4,
                category = 'consumo',
                icon = 'sandes',
                quality = 92,
                consumable = true,
                effects = { hunger = 45, stress = -5 },
                metadata = {
                    alergias = 'Contém glúten e lacticínios'
                }
            },
            cafe_bica = {
                label = 'Café Bica',
                description = 'Chávena de expresso curto tirado numa cafetaria lisboeta. Aumenta o foco mas sobe o stress.',
                weight = 0.12,
                stack = 8,
                category = 'consumo',
                icon = 'cafe',
                quality = 88,
                consumable = true,
                effects = { stress = 8, hunger = -5, thirst = -8 },
                metadata = {
                    intensidade = 'Forte'
                }
            },
            pastel_nata = {
                label = 'Pastel de Nata Artesanal',
                description = 'Doce conventual crocante com creme de ovos e toque de canela.',
                weight = 0.18,
                stack = 10,
                category = 'consumo',
                icon = 'pastel-nata',
                quality = 95,
                consumable = true,
                effects = { hunger = 28, stress = -4 },
                metadata = {
                    confeitaria = 'Belém',
                    servido = 'Polvilhado com canela'
                }
            },
            galao = {
                label = 'Galão Alto',
                description = 'Café com leite servido em copo alto, perfeito para manhãs na pastelaria.',
                weight = 0.25,
                stack = 6,
                category = 'consumo',
                icon = 'galao',
                quality = 92,
                consumable = true,
                effects = { stress = -6, hunger = -3, thirst = 12 },
                metadata = {
                    leite = 'Meio gordo',
                    torrefacao = 'Clássica'
                }
            },
            sumo_laranja = {
                label = 'Sumo Natural de Laranja do Algarve',
                description = 'Copo de sumo espremido na hora com laranjas doces do barrocal algarvio.',
                weight = 0.30,
                stack = 6,
                category = 'consumo',
                icon = 'sumo-laranja',
                quality = 97,
                consumable = true,
                effects = { thirst = 35, stress = -2 },
                metadata = {
                    origem = 'Silves',
                    vitaminas = 'Vitamina C elevada'
                }
            },
            kit_primeiros_socorros = {
                label = 'Kit de Primeiros Socorros',
                description = 'Estojo com ligaduras, desinfetante, talas e analgésicos. Essencial para PSP, GNR e INEM.',
                weight = 1.65,
                stack = 2,
                category = 'saude',
                icon = 'kit-medico',
                quality = 100,
                consumable = true,
                effects = { stress = -15 },
                metadata = {
                    validade = '2026-03',
                    fabricante = 'Laboratórios Bial'
                }
            },
            desfibrilhador_portatil = {
                label = 'Desfibrilhador Portátil',
                description = 'Dispositivo automático com pads pré-instalados para situações de paragem cardiorrespiratória.',
                weight = 3.40,
                stack = 1,
                category = 'saude',
                icon = 'desfibrilhador',
                quality = 100,
                consumable = false,
                effects = {},
                metadata = {
                    homologacao = 'INFARMED 2024',
                    registo = 'AED-PT-5542'
                },
                unique = true
            },
            cartao_cidadao = {
                label = 'Cartão de Cidadão',
                description = 'Documento oficial de identificação emitido pela República Portuguesa.',
                weight = 0.02,
                stack = 1,
                category = 'documentos',
                icon = 'cartao',
                quality = 100,
                consumable = false,
                effects = {},
                metadata = {
                    emissor = 'República Portuguesa'
                },
                unique = true
            },
            carta_conducao = {
                label = 'Carta de Condução',
                description = 'Licença de condução com categorias A, B e C emitida pelo IMT.',
                weight = 0.02,
                stack = 1,
                category = 'documentos',
                icon = 'carta',
                quality = 98,
                consumable = false,
                effects = {},
                metadata = {
                    categorias = 'A/B/C',
                    autoridade = 'IMT'
                },
                unique = true
            },
            tablet_empresarial = {
                label = 'Tablet Empresarial',
                description = 'Dispositivo com VPN corporativa, aplicações de logística e assinatura digital.',
                weight = 1.10,
                stack = 1,
                category = 'tecnologia',
                icon = 'tablet',
                quality = 95,
                consumable = false,
                effects = {},
                metadata = {
                    conectividade = '5G + Wi-Fi',
                    encriptacao = 'AES-256'
                }
            },
            smartphone_5g = {
                label = 'Smartphone 5G Desbloqueado',
                description = 'Terminal topo de gama com MB Way, app ePortugal e chaves digitais para RP.',
                weight = 0.22,
                stack = 1,
                category = 'tecnologia',
                icon = 'smartphone',
                quality = 99,
                consumable = false,
                effects = {},
                metadata = {
                    garantia = '24 meses',
                    operador = 'Livre de operador'
                },
                unique = true
            },
            router_fibra = {
                label = 'Router Fibra Wi-Fi 6',
                description = 'Equipamento certificado pela ANACOM com suporte a ligações gigabit residenciais.',
                weight = 1.35,
                stack = 2,
                category = 'tecnologia',
                icon = 'router',
                quality = 96,
                consumable = false,
                effects = {},
                metadata = {
                    operador = 'NOS/Vodafone',
                    tecnologia = 'Wi-Fi 6 + OFDMA'
                }
            },
            radio_tetra = {
                label = 'Rádio TETRA PSP/GNR',
                description = 'Terminal seguro com canais de emergência nacionais e botão SOS.',
                weight = 0.55,
                stack = 1,
                category = 'tecnologia',
                icon = 'radio',
                quality = 97,
                consumable = false,
                effects = { stress = -5 },
                metadata = {
                    canais = '112, PSP1, GNR1',
                    cifragem = 'Chave 2024/07'
                },
                unique = true
            },
            ferramenta_multiservico = {
                label = 'Ferramenta Multi-serviço',
                description = 'Canivete multifunções com chaves sextavadas, alicate e cortador de cabos.',
                weight = 0.48,
                stack = 1,
                category = 'ferramentas',
                icon = 'ferramenta',
                quality = 90,
                consumable = false,
                effects = {},
                metadata = {
                    usos = 'Construção civil, manutenção urbana'
                }
            },
            kit_manutencao_rodoviaria = {
                label = 'Kit de Manutenção Rodoviária',
                description = 'Inclui triângulos, colete refletor, manómetro digital e compressor portátil.',
                weight = 4.20,
                stack = 1,
                category = 'ferramentas',
                icon = 'kit-rodoviario',
                quality = 93,
                consumable = false,
                effects = { stress = -4 },
                metadata = {
                    homologacao = 'IMT 2024',
                    cobertura = 'Veículos pesados e ligeiros'
                }
            },
            saco_lixo_reforcado = {
                label = 'Saco de Lixo Reforçado',
                description = 'Saco industrial fornecido pelos serviços de higiene urbana para recolha seletiva.',
                weight = 0.45,
                stack = 15,
                category = 'ferramentas',
                icon = 'ferramenta',
                quality = 100,
                consumable = false,
                effects = {},
                metadata = {
                    reutilizavel = 'Sim',
                    sector = 'Limpeza Urbana'
                }
            },
            fardo_reciclaveis = {
                label = 'Fardo de Recicláveis Compactado',
                description = 'Plásticos e cartão prensados prontos para entrega em estação municipal.',
                weight = 8.0,
                stack = 4,
                category = 'ferramentas',
                icon = 'ferramenta',
                quality = 90,
                consumable = false,
                effects = {},
                metadata = {
                    origem = 'EcoPonto Lisboa',
                    certificado = 'AMBIPORT 2024'
                }
            },
            manifesto_carga = {
                label = 'Manifesto de Carga Digital',
                description = 'Documento obrigatório com o inventário de abastecimento e carimbo eletrónico.',
                weight = 0.15,
                stack = 1,
                category = 'documentos',
                icon = 'cartao',
                quality = 100,
                consumable = false,
                effects = {},
                metadata = {
                    emissor = 'Logística Nacional',
                    validacao = 'QR Code IMT'
                },
                unique = true
            },
            kit_investigacao_criminal = {
                label = 'Kit de Investigação Criminal',
                description = 'Maleta com pó de revelação, swabs de ADN e formulários PJ.',
                weight = 2.8,
                stack = 1,
                category = 'ferramentas',
                icon = 'ferramenta',
                quality = 100,
                consumable = false,
                effects = {},
                metadata = {
                    laboratorio = 'PJ - LPC',
                    validade = '2025-12'
                },
                unique = true
            },
            evidencia_embalada = {
                label = 'Evidência Embalada',
                description = 'Envelope selado com recolha forense catalogada pela PJ.',
                weight = 0.6,
                stack = 5,
                category = 'documentos',
                icon = 'carta',
                quality = 100,
                consumable = false,
                effects = {},
                metadata = {
                    cadeiaCustodia = 'Inviolável',
                    destino = 'Laboratório Forense'
                }
            },
            extintor_portatil = {
                label = 'Extintor Portátil ABC',
                description = 'Extintor de pó químico com certificação ANEPC para uso em ocorrências urbanas.',
                weight = 3.6,
                stack = 1,
                category = 'ferramentas',
                icon = 'kit-rodoviario',
                quality = 95,
                consumable = true,
                effects = { stress = -8 },
                metadata = {
                    pressao = '12 bar',
                    recarga = '2025-01'
                }
            },
            manual_conducao = {
                label = 'Manual de Condução IMT',
                description = 'Livro com regras de trânsito portuguesas usado na escola de condução.',
                weight = 0.55,
                stack = 2,
                category = 'documentos',
                icon = 'carta',
                quality = 100,
                consumable = false,
                effects = { stress = -3 },
                metadata = {
                    emissor = 'IMT',
                    edicao = '2024'
                }
            },
            passe_comboios_func = {
                label = 'Passe CP Trabalhador',
                description = 'Título mensal para maquinistas e revisores com acesso a todas as linhas do serviço.',
                weight = 0.12,
                stack = 1,
                category = 'documentos',
                icon = 'cartao',
                quality = 100,
                consumable = false,
                effects = {},
                metadata = {
                    validade = 'Mensal',
                    zona = 'Urbano + Regional'
                },
                unique = true
            },
            cracha_profissional = {
                label = 'Crachá Profissional',
                description = 'Identificação visível para PSP, GNR, PJ, INEM e bombeiros.',
                weight = 0.08,
                stack = 1,
                category = 'documentos',
                icon = 'cartao',
                quality = 100,
                consumable = false,
                effects = {},
                metadata = {
                    emissor = 'Entidade empregadora',
                    autenticacao = 'Holograma nacional'
                },
                unique = true
            }
        }
    },
    Jobs = {
        desempregado = {
            label = 'Desempregado',
            salary = 80,
            description = 'Sem emprego fixo. Recebe subsídio básico do estado.'
        },
        psp = {
            label = 'Polícia de Segurança Pública',
            salary = 1350,
            radio = 'Canal 1',
            callsignPrefix = 'PSP',
            description = 'Responsável por manter a ordem pública e responder a emergências.',
            allowances = {
                { label = 'Subsídio de risco', amount = 120, taxable = true },
                { label = 'Abono de farda', amount = 65, taxable = false }
            }
        },
        gnr = {
            label = 'Guarda Nacional Republicana',
            salary = 1280,
            radio = 'Canal 4',
            callsignPrefix = 'GNR',
            description = 'Garante a segurança das zonas rurais e nacionais.',
            allowances = {
                { label = 'Suplemento patrulha', amount = 95, taxable = true },
                { label = 'Ajuda de custo deslocações', amount = 80, taxable = false }
            }
        },
        pj = {
            label = 'Polícia Judiciária',
            salary = 1620,
            radio = 'Canal 5',
            callsignPrefix = 'PJ',
            description = 'Investigação criminal especializada e combate à corrupção.',
            allowances = {
                { label = 'Subsídio de investigação', amount = 180, taxable = true }
            }
        },
        inem = {
            label = 'INEM',
            salary = 1220,
            radio = 'Canal 2',
            callsignPrefix = 'INEM',
            description = 'Profissionais de emergência médica preparados para salvar vidas.',
            allowances = {
                { label = 'Suplemento emergência', amount = 150, taxable = true },
                { label = 'Alimentação', amount = 90, taxable = false }
            }
        },
        bombeiros = {
            label = 'Bombeiros Sapadores',
            salary = 1180,
            radio = 'Canal 7',
            callsignPrefix = 'BOM',
            description = 'Resposta a incêndios urbanos e desencarceramentos.',
            allowances = {
                { label = 'Risco operacional', amount = 110, taxable = true }
            }
        },
        finanças = {
            label = 'Autoridade Tributária',
            salary = 1450,
            radio = 'Canal 8',
            callsignPrefix = 'AT',
            description = 'Fiscalização fiscal, cobrança de impostos e auditorias económicas.',
            allowances = {
                { label = 'Suplemento de fiscalização', amount = 130, taxable = true }
            }
        },
        camara = {
            label = 'Câmara Municipal',
            salary = 980,
            radio = 'Canal 9',
            callsignPrefix = 'CM',
            description = 'Gestão urbana, obras municipais e licenças.',
            allowances = {
                { label = 'Subsídio refeição', amount = 75, taxable = false }
            }
        },
        saude = {
            label = 'Serviço Nacional de Saúde',
            salary = 1320,
            radio = 'Canal 10',
            callsignPrefix = 'SNS',
            description = 'Médicos, enfermeiros e auxiliares hospitalares.',
            allowances = {
                { label = 'Horas extraordinárias', amount = 210, taxable = true }
            }
        },
        ensino = {
            label = 'Ministério da Educação',
            salary = 1185,
            radio = 'Canal 11',
            callsignPrefix = 'ME',
            description = 'Professores e auxiliares educativos em escolas públicas.',
            allowances = {
                { label = 'Crédito horário', amount = 95, taxable = true }
            }
        },
        agricultura = {
            label = 'Cooperativa Agrícola',
            salary = 910,
            radio = 'Canal 12',
            callsignPrefix = 'AGRO',
            description = 'Produção agrícola, exportação e mercado abastecedor.',
            allowances = {
                { label = 'Incentivo produção', amount = 85, taxable = false }
            }
        },
        taxi = {
            label = 'Táxis de Lisboa',
            salary = 820,
            radio = 'Canal 3',
            callsignPrefix = 'TAXI',
            description = 'Transporte urbano autorizado com tarifas regulamentadas.',
            allowances = {
                { label = 'Noites e fins-de-semana', amount = 120, taxable = true }
            }
        },
        instrutor_conducao = {
            label = 'Instrutor de Condução',
            salary = 1020,
            radio = 'Canal 17',
            callsignPrefix = 'IMT',
            description = 'Formação e avaliação prática para cartas de condução nas escolas portuguesas.',
            allowances = {
                { label = 'Subsídio pedagógico', amount = 85, taxable = true },
                { label = 'Ajuda de custo combustível', amount = 45, taxable = false }
            }
        },
        ctt = {
            label = 'CTT - Correios de Portugal',
            salary = 980,
            radio = 'Canal 13',
            callsignPrefix = 'CTT',
            description = 'Distribuição postal, encomendas e balcões públicos.',
            allowances = {
                { label = 'Subsídio de distribuição', amount = 60, taxable = false }
            }
        },
        metro = {
            label = 'Metro de Lisboa',
            salary = 1100,
            radio = 'Canal 14',
            callsignPrefix = 'METRO',
            description = 'Operadores e manutenção de transporte metropolitano.',
            allowances = {
                { label = 'Turnos rotativos', amount = 140, taxable = true }
            }
        },
        lixeiro = {
            label = 'Serviços de Higiene Urbana',
            salary = 900,
            radio = 'Canal 15',
            callsignPrefix = 'LIMP',
            description = 'Limpeza de ruas, recolha de resíduos e lavagem urbana.',
            allowances = {
                { label = 'Turnos noturnos', amount = 70, taxable = true },
                { label = 'Risco biológico', amount = 45, taxable = false }
            }
        },
        camionista = {
            label = 'Logística Nacional de Abastecimentos',
            salary = 1280,
            radio = 'Canal 16',
            callsignPrefix = 'LOG',
            description = 'Transporta mercadorias e abastece lojas, oficinas e empresas.',
            allowances = {
                { label = 'Subsídio de deslocação', amount = 160, taxable = false },
                { label = 'Prémio de entrega', amount = 90, taxable = true }
            }
        },
        asae = {
            label = 'Autoridade de Segurança Alimentar e Económica',
            salary = 1420,
            radio = 'Canal 17',
            callsignPrefix = 'ASAE',
            description = 'Fiscalização económica, alimentar e sanitária a nível nacional.',
            allowances = {
                { label = 'Ajuda de custo de inspeção', amount = 110, taxable = false }
            }
        },
        aima = {
            label = 'Agência para a Integração, Migrações e Asilo',
            salary = 1325,
            radio = 'Canal 18',
            callsignPrefix = 'AIMA',
            description = 'Gestão de fronteiras civis, imigração e processos de asilo.',
            allowances = {
                { label = 'Deslocações a centros temporários', amount = 95, taxable = false }
            }
        },
        tribunal = {
            label = 'Tribunal Judicial',
            salary = 1680,
            radio = 'Canal 19',
            callsignPrefix = 'TRIB',
            description = 'Juízes e oficiais de justiça responsáveis por decisões judiciais.',
            allowances = {
                { label = 'Suplemento de diligências', amount = 180, taxable = true }
            }
        },
        advocacia = {
            label = 'Ordem dos Advogados',
            salary = 1520,
            radio = 'Canal 20',
            callsignPrefix = 'OAP',
            description = 'Advogados e solicitadores especializados em processos portugueses.',
            allowances = {
                { label = 'Horas extraordinárias', amount = 130, taxable = true }
            }
        },
        mecanico = {
            label = 'Oficina Certificada',
            salary = 1050,
            radio = 'Canal 21',
            callsignPrefix = 'MECA',
            description = 'Mecânicos, bate-chapas e eletricistas automóvel.',
            allowances = {
                { label = 'Subsídio de ferramentas', amount = 85, taxable = false },
                { label = 'Prémio de serviço urgente', amount = 60, taxable = true }
            }
        },
        industria = {
            label = 'Parque Industrial Nacional',
            salary = 980,
            radio = 'Canal 22',
            callsignPrefix = 'IND',
            description = 'Produção fabril, autopeças e cadeias de montagem.',
            allowances = {
                { label = 'Turnos industriais', amount = 120, taxable = true }
            }
        },
        portuaria = {
            label = 'Autoridade Portuária',
            salary = 1275,
            radio = 'Canal 23',
            callsignPrefix = 'PORT',
            description = 'Gestão de docas, fiscalização marítima e logística portuária.',
            allowances = {
                { label = 'Suplemento marítimo', amount = 105, taxable = false }
            }
        },
        pescador = {
            label = 'Cooperativa de Pescas',
            salary = 890,
            radio = 'Canal 24',
            callsignPrefix = 'PESC',
            description = 'Pesca costeira, venda em lota e abastecimento de restaurantes.',
            allowances = {
                { label = 'Prémio de captura', amount = 75, taxable = true }
            }
        },
        marinha = {
            label = 'Marinha Portuguesa',
            salary = 1400,
            radio = 'Canal 25',
            callsignPrefix = 'MAR',
            description = 'Operações navais, busca e salvamento e patrulha costeira.',
            allowances = {
                { label = 'Suplemento embarcado', amount = 140, taxable = true }
            }
        },
        forcas_armadas = {
            label = 'Exército Português',
            salary = 1380,
            radio = 'Canal 26',
            callsignPrefix = 'EX',
            description = 'Tropas terrestres, logística militar e missões de apoio civil.',
            allowances = {
                { label = 'Subsídio de missão', amount = 150, taxable = true }
            }
        },
        energia = {
            label = 'Operador Energético Nacional',
            salary = 1285,
            radio = 'Canal 27',
            callsignPrefix = 'ENR',
            description = 'Manutenção de rede elétrica, subestações e resposta a avarias.',
            allowances = {
                { label = 'Piquete 24/7', amount = 115, taxable = true }
            }
        },
        telecom = {
            label = 'Operador de Telecomunicações',
            salary = 1220,
            radio = 'Canal 28',
            callsignPrefix = 'TEL',
            description = 'Instalação de fibra, manutenção de antenas e suporte técnico.',
            allowances = {
                { label = 'Ajuda de custo deslocações', amount = 90, taxable = false }
            }
        },
        turismo = {
            label = 'Turismo de Portugal',
            salary = 1180,
            radio = 'Canal 29',
            callsignPrefix = 'TUR',
            description = 'Guias turísticos, promoção regional e eventos culturais.',
            allowances = {
                { label = 'Bónus de temporada alta', amount = 80, taxable = true }
            }
        },
        restauracao = {
            label = 'Rede de Restauração',
            salary = 940,
            radio = 'Canal 30',
            callsignPrefix = 'FOOD',
            description = 'Chefs, pastelaria, cafetarias e serviço de mesa.',
            allowances = {
                { label = 'Subsídio de refeição', amount = 65, taxable = false }
            }
        },
        hotelaria = {
            label = 'Hotelaria & Resorts',
            salary = 1020,
            radio = 'Canal 30A',
            callsignPrefix = 'HOT',
            description = 'Receção, concierge, housekeeping e gestão de eventos.',
            allowances = {
                { label = 'Serviço noturno', amount = 70, taxable = true },
                { label = 'Subsídio de alojamento', amount = 55, taxable = false }
            }
        },
        supermercado = {
            label = 'Hipermercado Nacional',
            salary = 920,
            radio = 'Canal 30B',
            callsignPrefix = 'MKT',
            description = 'Reposição, caixas, talho, peixaria e atendimento ao cliente.',
            allowances = {
                { label = 'Subsídio de alimentação', amount = 60, taxable = false }
            }
        },
        mercearia = {
            label = 'Mercearia de Bairro',
            salary = 780,
            radio = 'Canal 30C',
            callsignPrefix = 'MERC',
            description = 'Comércio local com entregas de proximidade e atendimento familiar.',
            allowances = {
                { label = 'Bónus de fidelização', amount = 45, taxable = true }
            }
        },
        padaria = {
            label = 'Padaria Tradicional',
            salary = 860,
            radio = 'Canal 30D',
            callsignPrefix = 'PAO',
            description = 'Forneio de pão, pastelaria e distribuição matinal.',
            allowances = {
                { label = 'Turno da madrugada', amount = 65, taxable = true }
            }
        },
        jornalista = {
            label = 'Agência de Notícias',
            salary = 1120,
            radio = 'Canal 31',
            callsignPrefix = 'NEWS',
            description = 'Reportagem, entrevistas e cobertura de eventos nacionais.',
            allowances = {
                { label = 'Bónus de reportagem', amount = 70, taxable = true }
            }
        },
        seguranca_privada = {
            label = 'Segurança Privada',
            salary = 960,
            radio = 'Canal 32',
            callsignPrefix = 'SEC',
            description = 'Proteção de eventos, transporte de valores e rondas privadas.',
            allowances = {
                { label = 'Suplemento noturno', amount = 55, taxable = true }
            }
        },
        limpezas = {
            label = 'Serviço de Limpezas',
            salary = 820,
            radio = 'Canal 33',
            callsignPrefix = 'LIMPDOM',
            description = 'Equipa de limpezas domésticas, condomínios e escritórios.',
            allowances = {
                { label = 'Subsídio deslocações urbanas', amount = 40, taxable = false }
            }
        },
        construcao = {
            label = 'Construção Civil',
            salary = 1150,
            radio = 'Canal 34',
            callsignPrefix = 'OBRA',
            description = 'Pedreiros, carpinteiros, gruas e fiscalização de obra.',
            allowances = {
                { label = 'Risco operacional', amount = 90, taxable = true }
            }
        },
        arquitetura = {
            label = 'Atelier de Arquitetura',
            salary = 1380,
            radio = 'Canal 35',
            callsignPrefix = 'ARQ',
            description = 'Projetos urbanísticos, licenças e direção técnica.',
            allowances = {
                { label = 'Prémio de projeto aprovado', amount = 120, taxable = true }
            }
        },
        imobiliaria = {
            label = 'Mediador Imobiliário',
            salary = 1100,
            radio = 'Canal 36',
            callsignPrefix = 'IMOB',
            description = 'Angariação, visitas guiadas e contratos de arrendamento.',
            allowances = {
                { label = 'Comissão de vendas', amount = 150, taxable = true }
            }
        },
        banca = {
            label = 'Banca Comercial',
            salary = 1520,
            radio = 'Canal 37',
            callsignPrefix = 'BANCO',
            description = 'Gestores de conta, crédito à habitação e tesouraria.',
            allowances = {
                { label = 'Subsídio de refeição', amount = 80, taxable = false }
            }
        },
        seguros = {
            label = 'Seguradora Nacional',
            salary = 1190,
            radio = 'Canal 38',
            callsignPrefix = 'SEGURO',
            description = 'Consultores, peritos avaliadores e apoio ao cliente.',
            allowances = {
                { label = 'Prémio de carteira', amount = 95, taxable = true }
            }
        },
        tecnologia = {
            label = 'Tecnologia & Software',
            salary = 1450,
            radio = 'Canal 39',
            callsignPrefix = 'TECH',
            description = 'Desenvolvedores, suporte técnico e infraestruturas digitais.',
            allowances = {
                { label = 'Teletrabalho', amount = 70, taxable = false }
            }
        },
        tvde = {
            label = 'TVDE Portugal',
            salary = 880,
            radio = 'Canal 40',
            callsignPrefix = 'TVDE',
            description = 'Motoristas TVDE licenciados para transporte urbano sob chamada.',
            allowances = {
                { label = 'Bónus avaliação 5★', amount = 55, taxable = true }
            }
        },
        autocarros = {
            label = 'Carris Metropolitana',
            salary = 1025,
            radio = 'Canal 41',
            callsignPrefix = 'BUS',
            description = 'Motoristas e fiscalização de carreiras intermunicipais.',
            allowances = {
                { label = 'Turno prolongado', amount = 65, taxable = true }
            }
        },
        comboios = {
            label = 'Comboios de Portugal',
            salary = 1180,
            radio = 'Canal 42',
            callsignPrefix = 'CP',
            description = 'Maquinistas, revisores e operação ferroviária nacional.',
            allowances = {
                { label = 'Subsídio de quilometragem', amount = 85, taxable = false }
            }
        },
        aviacao = {
            label = 'TAP Air Portugal',
            salary = 1680,
            radio = 'Canal 43',
            callsignPrefix = 'TAP',
            description = 'Tripulação de cabine, pilotos e serviços de escala.',
            allowances = {
                { label = 'Ajuda de custo internacional', amount = 160, taxable = false }
            }
        }
    },
    JobSites = {
        psp = {
            label = 'Comando PSP | Moscavide',
            duty = vector3(441.12, -981.12, 30.69),
            garage = vector4(452.55, -1020.79, 28.45, 88.0),
            locker = vector3(458.31, -988.74, 30.69),
            vehicles = {
                { id = 'psp_vtr', label = 'Viatura Tático-Ligeira', model = 'police3', platePrefix = 'PSP', livery = 1, colours = { primary = 111, secondary = 111 } },
                { id = 'psp_trânsito', label = 'Motociclo Trânsito', model = 'policeb', platePrefix = 'PSP', colours = { primary = 111, secondary = 0 } },
                { id = 'psp_geo', label = 'Carrinha GEO', model = 'riot', platePrefix = 'GEO', colours = { primary = 0, secondary = 0 }, extras = { [1] = true, [2] = true } }
            },
            items = {
                { name = 'cracha_profissional', count = 1 },
                { name = 'radio_tetra', count = 1 },
                { name = 'kit_primeiros_socorros', count = 2 }
            }
        },
        gnr = {
            label = 'Quartel GNR | Paleto',
            duty = vector3(-437.14, 6020.03, 31.49),
            garage = vector4(-450.64, 6004.81, 31.34, 40.0),
            locker = vector3(-441.71, 6015.01, 31.72),
            vehicles = {
                { id = 'gnr_patrol', label = 'Duster Patrulha', model = 'sheriff2', platePrefix = 'GNR', colours = { primary = 43, secondary = 43 } },
                { id = 'gnr_tatico', label = 'Pickup Tática', model = 'mesa3', platePrefix = 'GNR', colours = { primary = 43, secondary = 111 }, extras = { [1] = true } },
                { id = 'gnr_moto', label = 'Moto Rural', model = 'sanchez', platePrefix = 'GNR', colours = { primary = 43, secondary = 43 } }
            },
            items = {
                { name = 'cracha_profissional', count = 1 },
                { name = 'radio_tetra', count = 1 },
                { name = 'kit_manutencao_rodoviaria', count = 1 }
            }
        },
        pj = {
            label = 'Polícia Judiciária | Sede',
            duty = vector3(-1100.34, -826.15, 19.31),
            garage = vector4(-1113.48, -852.14, 13.54, 37.0),
            locker = vector3(-1106.92, -828.66, 19.31),
            vehicles = {
                { id = 'pj_civil', label = 'Viatura Investigação', model = 'fbi2', platePrefix = 'PJ', colours = { primary = 0, secondary = 0 } },
                { id = 'pj_forense', label = 'Carrinha Forense', model = 'speedo', platePrefix = 'PJFS', colours = { primary = 0, secondary = 0 } }
            },
            items = {
                { name = 'cracha_profissional', count = 1 },
                { name = 'radio_tetra', count = 1 },
                { name = 'kit_investigacao_criminal', count = 1 },
                { name = 'evidencia_embalada', count = 2 }
            }
        },
        inem = {
            label = 'INEM | Sede Central',
            duty = vector3(307.04, -594.94, 43.28),
            garage = vector4(295.12, -607.41, 43.30, 70.0),
            locker = vector3(313.10, -597.71, 43.28),
            vehicles = {
                { id = 'inem_ambulancia', label = 'Ambulância Suporte Básico', model = 'ambulance', platePrefix = 'INEM', colours = { primary = 88, secondary = 88 }, extras = { [1] = true } },
                { id = 'inem_mota', label = 'Moto de Emergência', model = 'bati2', platePrefix = 'INEM', colours = { primary = 88, secondary = 0 } },
                { id = 'inem_chefe', label = 'SUV Comando', model = 'granger', platePrefix = 'INEM', colours = { primary = 88, secondary = 111 } }
            },
            items = {
                { name = 'cracha_profissional', count = 1 },
                { name = 'radio_tetra', count = 1 },
                { name = 'kit_primeiros_socorros', count = 3 },
                { name = 'desfibrilhador_portatil', count = 1 }
            }
        },
        bombeiros = {
            label = 'Quartel Sapadores | Rockford',
            duty = vector3(-635.87, -121.04, 38.01),
            garage = vector4(-630.81, -123.16, 38.01, 297.0),
            locker = vector3(-624.10, -106.76, 38.01),
            vehicles = {
                { id = 'vlci', label = 'VLCI Urbana', model = 'firetruk', platePrefix = 'BOM', colours = { primary = 28, secondary = 28 }, extras = { [1] = true } },
                { id = 'vfcid', label = 'VFCI Defesa', model = 'barracks', platePrefix = 'BOM', colours = { primary = 28, secondary = 28 } },
                { id = 'resgate', label = 'Viatura de Resgate', model = 'ambulance', platePrefix = 'RSQ', colours = { primary = 28, secondary = 28 } }
            },
            items = {
                { name = 'cracha_profissional', count = 1 },
                { name = 'radio_tetra', count = 1 },
                { name = 'extintor_portatil', count = 1 },
                { name = 'kit_primeiros_socorros', count = 2 }
            }
        },
        lixeiro = {
            label = 'Higiene Urbana | Beato',
            duty = vector3(-321.82, -1521.77, 27.54),
            garage = vector4(-333.10, -1525.20, 27.54, 90.0),
            locker = vector3(-327.88, -1511.42, 27.54),
            vehicles = {
                { id = 'rsu', label = 'Camião RSU', model = 'trash2', platePrefix = 'RSU', colours = { primary = 53, secondary = 111 }, extras = { [1] = true, [2] = false } },
                { id = 'seletiva', label = 'Recolha Seletiva', model = 'trash', platePrefix = 'REC', livery = 1, colours = { primary = 42, secondary = 42 } },
                { id = 'varredoura', label = 'Varredoura Urbana', model = 'utillitruck3', platePrefix = 'VARR', extras = { [1] = true, [2] = true, [7] = true }, colours = { primary = 55, secondary = 120 } }
            },
            items = {
                { name = 'saco_lixo_reforcado', count = 5 },
                { name = 'kit_manutencao_rodoviaria', count = 1 }
            }
        },
        camionista = {
            label = 'Logística de Abastecimento | Porto de Lisboa',
            duty = vector3(1201.75, -3232.54, 5.80),
            garage = vector4(1185.91, -3237.81, 6.03, 86.0),
            locker = vector3(1208.39, -3249.15, 5.74),
            vehicles = {
                { id = 'tractor', label = 'Trator Logístico', model = 'phantom', platePrefix = 'LOG', colours = { primary = 28, secondary = 28 } },
                { id = 'mulo', label = 'Médio Urbano', model = 'mule3', platePrefix = 'LOG', colours = { primary = 120, secondary = 120 } },
                { id = 'reboque', label = 'Camião Plataforma', model = 'packer', platePrefix = 'LOG', colours = { primary = 28, secondary = 28 } }
            },
            items = {
                { name = 'manifesto_carga', count = 1 },
                { name = 'kit_manutencao_rodoviaria', count = 1 }
            }
        },
        instrutor_conducao = {
            label = 'Escola de Condução | Olivais',
            duty = vector3(-42.25, -1110.72, 26.44),
            garage = vector4(-27.18, -1094.02, 26.42, 331.0),
            locker = vector3(-40.62, -1113.15, 26.44),
            vehicles = {
                { id = 'aula_c', label = 'Compacto de Aulas', model = 'blista', platePrefix = 'AULA', colours = { primary = 28, secondary = 28 } },
                { id = 'aula_e', label = 'Económico Urbano', model = 'panto', platePrefix = 'AULA', colours = { primary = 28, secondary = 111 } },
                { id = 'aula_mota', label = 'Moto A2', model = 'bati', platePrefix = 'AULA', colours = { primary = 28, secondary = 0 } }
            },
            items = {
                { name = 'manual_conducao', count = 1 },
                { name = 'kit_manutencao_rodoviaria', count = 1 }
            }
        },
        construcao = {
            label = 'Base de Obra | Centro',
            duty = vector3(-152.21, -942.48, 29.27),
            garage = vector4(-158.42, -936.28, 29.27, 70.0),
            locker = vector3(-145.33, -945.02, 29.64),
            vehicles = {
                { id = 'betoneira', label = 'Betoneira MAN', model = 'mixer', platePrefix = 'OBRA', colours = { primary = 47, secondary = 47 } },
                { id = 'basculante', label = 'Basculante Arocs', model = 'tiptruck', platePrefix = 'OBRA', colours = { primary = 28, secondary = 28 } },
                { id = 'telehandler', label = 'Manipulador Telescópico', model = 'handler', platePrefix = 'OBRA', colours = { primary = 42, secondary = 42 }, extras = { [1] = false } }
            },
            items = {
                { name = 'ferramenta_multiservico', count = 1 },
                { name = 'kit_manutencao_rodoviaria', count = 1 }
            }
        },
        comboios = {
            label = 'Comboios de Portugal | Estação Técnica',
            duty = vector3(-613.12, -1612.45, 33.01),
            garage = vector4(-618.75, -1618.32, 33.01, 128.0),
            locker = vector3(-607.80, -1597.71, 27.01),
            vehicles = {
                { id = 'freight', label = 'Locomotiva Linha Norte', model = 'freight', platePrefix = 'CP' },
                { id = 'urbano', label = 'Composição Urbana', model = 'metrotrain', platePrefix = 'CPU' }
            },
            items = {
                { name = 'passe_comboios_func', count = 1 },
                { name = 'radio_tetra', count = 1 }
            }
        }
    },
    Economy = {
        PaycheckIntervalMinutes = 10,
        MunicipalTaxRate = 0.015,
        IRS = {
            brackets = {
                { upTo = 7479, rate = 0.145 },
                { upTo = 11284, rate = 0.235 },
                { upTo = 15992, rate = 0.285 },
                { upTo = 20700, rate = 0.35 },
                { upTo = 26355, rate = 0.37 },
                { upTo = 38632, rate = 0.435 },
                { upTo = 50483, rate = 0.45 },
                { upTo = 78834, rate = 0.48 },
                { rate = 0.495 } -- acima de 78.834€
            },
            solidarityThreshold = 80000,
            solidarityRate = 0.025
        },
        SocialSecurity = {
            employeeRate = 0.11,
            employerRate = 0.2375,
            unemploymentRate = 0.01
        },
        Interest = {
            intervalMinutes = 30,
            baseRate = 0.0006,
            savingsBonusRate = 0.001,
            minimumBalanceForBonus = 5000
        }
    },
    Permissions = {
        managementGroups = {
            'group.admin',
            'group.moderador'
        }
    }
}

Config = {}

-- Sistema de IA Administrativo Português
Config.AdminAI = {
    -- Informações do assistente virtual
    assistant = {
        name = "ARIA", -- Assistente de Roleplay e Integração Automática
        full_name = "ARIA - Assistente de Roleplay e Integração Automática",
        personality = "portuguesa",
        response_style = "profissional_mas_amigável"
    },

    -- Configurações de ativação
    activation = {
        keywords = {
            "aria", "assistente", "ajuda", "admin", "suporte", "bug", "problema", 
            "stuck", "preso", "erro", "glitch", "reportar", "report"
        },
        commands = {
            "/aria", "/ajuda", "/suporte", "/bug", "/report", "/stuck"
        },
        auto_detection = true, -- Detectar automaticamente problemas
        response_delay = {2, 5} -- 2-5 segundos para parecer natural
    },

    -- Capacidades do sistema
    capabilities = {
        -- Resolução automática de problemas
        auto_resolve = {
            stuck_players = true,        -- Destravar jogadores
            vehicle_issues = true,       -- Problemas com veículos
            inventory_bugs = true,       -- Bugs de inventário
            money_discrepancies = true,  -- Discrepâncias monetárias menores
            job_issues = true,           -- Problemas de trabalho
            housing_bugs = true,         -- Bugs de habitação
            phone_issues = true,         -- Problemas de telemóvel
            character_spawn = true       -- Problemas de spawn
        },

        -- Informação e suporte
        information = {
            server_rules = true,         -- Regras do servidor
            job_guides = true,           -- Guias de trabalhos
            economy_help = true,         -- Ajuda económica
            housing_info = true,         -- Informações de habitação
            vehicle_info = true,         -- Informações de veículos
            business_help = true,        -- Ajuda empresarial
            banking_support = true,      -- Suporte bancário
            general_faq = true          -- FAQ geral
        },

        -- Monitorização e detecção
        monitoring = {
            exploit_detection = true,    -- Detecção de exploits
            unusual_behavior = true,     -- Comportamento suspeito
            error_patterns = true,       -- Padrões de erro
            performance_issues = true,   -- Problemas de performance
            economy_anomalies = true,    -- Anomalias económicas
            duplication_attempts = true, -- Tentativas de duplicação
            teleport_abuse = true,       -- Abuso de teleporte
            speed_hacking = true        -- Speed hacking
        }
    },

    -- Níveis de severidade para escalação
    severity_levels = {
        low = {
            description = "Problemas menores que a IA pode resolver",
            auto_resolve = true,
            notify_admins = false,
            examples = {"stuck", "inventory bug", "vehicle spawn", "money display"}
        },
        medium = {
            description = "Problemas que requerem atenção mas não urgentes",
            auto_resolve = true,
            notify_admins = true,
            examples = {"economy discrepancy", "job bug", "housing issue"}
        },
        high = {
            description = "Problemas sérios que requerem intervenção humana",
            auto_resolve = false,
            notify_admins = true,
            escalate = true,
            examples = {"exploit detected", "harassment", "grief", "major bug"}
        },
        critical = {
            description = "Problemas críticos que requerem ação imediata",
            auto_resolve = false,
            notify_admins = true,
            escalate = true,
            priority = "urgent",
            examples = {"server crash", "mass exploit", "data corruption"}
        }
    },

    -- Base de conhecimento portuguesa
    knowledge_base = {
        server_info = {
            name = "RP Portugal",
            type = "QBCore Roleplay",
            language = "Português",
            timezone = "Europe/Lisbon",
            currency = "Euro (€)",
            population_limit = 32
        },

        common_issues = {
            stuck = {
                description = "Jogador preso numa localização",
                solutions = {"teleport_safe", "respawn_character", "reset_position"},
                auto_fix = true
            },
            vehicle_despawn = {
                description = "Veículo desapareceu incorretamente",
                solutions = {"respawn_vehicle", "check_garage", "insurance_claim"},
                auto_fix = true
            },
            inventory_desync = {
                description = "Inventário não sincronizado",
                solutions = {"refresh_inventory", "relog_suggestion", "item_recovery"},
                auto_fix = true
            },
            money_display = {
                description = "Dinheiro não aparece corretamente",
                solutions = {"refresh_hud", "check_bank", "transaction_verify"},
                auto_fix = true
            },
            job_not_working = {
                description = "Trabalho não funciona corretamente",
                solutions = {"restart_job", "check_requirements", "reset_job_data"},
                auto_fix = true
            }
        },

        portuguese_responses = {
            greetings = {
                "Olá! Sou a ARIA, assistente virtual do RP Portugal.",
                "Bom dia! Como posso ajudar hoje?",
                "Olá! Estou aqui para ajudar com qualquer problema.",
                "Boa tarde! Em que posso ser útil?"
            },
            acknowledgments = {
                "Compreendi o seu problema.",
                "Entendo a situação.",
                "Vou analisar isso imediatamente.",
                "Deixe-me verificar isso para si."
            },
            solutions = {
                "Encontrei uma solução para o seu problema.",
                "Consegui resolver essa questão.",
                "O problema foi corrigido.",
                "Tudo resolvido! Pode continuar."
            },
            escalations = {
                "Este problema requer a atenção de um administrador humano.",
                "Vou encaminhar isto para a equipa de administração.",
                "Registei o seu problema e notifiquei os administradores.",
                "Um administrador irá contactá-lo em breve."
            },
            apologies = {
                "Peço desculpa pelo inconveniente.",
                "Lamento que tenha encontrado este problema.",
                "Obrigada pela sua paciência.",
                "Desculpe pelo transtorno causado."
            }
        }
    },

    -- Configurações de IA e automação
    ai_settings = {
        learning_enabled = true,         -- Aprender com novos problemas
        pattern_recognition = true,      -- Reconhecer padrões de problemas
        auto_response_time = 3,         -- Tempo de resposta em segundos
        confidence_threshold = 0.8,      -- Confiança mínima para auto-resolver
        escalation_threshold = 0.6,      -- Quando escalar para humanos
        max_attempts = 3,               -- Máximo de tentativas de resolução
        learning_retention = 30,        // Dias para manter dados de aprendizagem
        update_frequency = 3600         -- Atualizar conhecimento a cada hora
    },

    -- Integrações com sistemas existentes
    integrations = {
        qb_core = true,
        pt_economy = true,
        pt_vehicle_system = true,
        pt_housing = true,
        pt_banking = true,
        pt_jobs = true,
        pt_police = true,
        pt_hospital = true,
        discord_logs = true,
        database_logging = true
    },

    -- Configurações de notificação
    notifications = {
        discord_webhook = "", -- URL do webhook Discord
        admin_groups = {"god", "admin", "moderator"},
        escalation_channels = {
            low = "general-logs",
            medium = "admin-alerts", 
            high = "urgent-admin",
            critical = "emergency"
        }
    },

    -- Limites e restrições
    limits = {
        max_daily_interactions = 50,    -- Por jogador
        cooldown_between_requests = 30, -- Segundos
        max_escalations_per_hour = 10,
        auto_resolve_limit = 20,        -- Por hora
        learning_data_limit = 1000      // Máximo de entradas aprendidas
    }
}

-- Configurações de debug e desenvolvimento
Config.Debug = {
    enabled = false,                    -- Ativar logs de debug
    verbose_logging = false,            -- Logs detalhados
    test_mode = false,                  -- Modo de teste
    mock_responses = false,             -- Respostas simuladas
    performance_monitoring = true       // Monitorizar performance
}
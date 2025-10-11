-- 🇵🇹 Advanced Career and Education Benefits System
-- Realistic Portuguese career progression and education advantages

local QBCore = exports['qb-core']:GetCoreObject()

-- Portuguese Career Progression System
local CareerSystem = {
    -- Education benefits (realistic Portuguese market)
    education_benefits = {
        sem_curso = {
            name = "Sem Curso Superior",
            salary_multiplier = 1.0,
            available_jobs = {
                "limpeza", "seguranca", "vendedor", "empregado_mesa", 
                "operario", "condutor", "ajudante_cozinha"
            },
            max_salary = 760, -- Salário mínimo
            promotion_chance = 0.1
        },
        licenciatura = {
            name = "Licenciatura",
            salary_multiplier = 1.4,
            available_jobs = {
                "administrativo", "tecnico", "professor_basico", "enfermeiro",
                "contabilista", "programador_junior", "designer", "jornalista"
            },
            max_salary = 1500,
            promotion_chance = 0.3,
            benefits = {
                "subsidio_formacao", "seguro_saude_empresa", "horario_flexivel"
            }
        },
        mestrado = {
            name = "Mestrado",
            salary_multiplier = 1.8,
            available_jobs = {
                "gestor", "engenheiro", "professor_secundario", "medico_geral",
                "arquiteto", "programador_senior", "consultor", "investigador",
                "diretor_departamento", "especialista_ti"
            },
            max_salary = 2800,
            promotion_chance = 0.5,
            benefits = {
                "carro_empresa", "subsidio_alimentacao_alto", "bonus_anual",
                "formacao_avancada", "seguro_saude_premium"
            },
            exclusive_opportunities = {
                "concursos_publicos_A", "cargos_direcao", "consultoria_internacional"
            }
        },
        doutoramento = {
            name = "Doutoramento",
            salary_multiplier = 2.2,
            available_jobs = {
                "professor_universitario", "investigador_senior", "consultor_senior",
                "diretor_geral", "especialista_medico", "ceo", "ministro"
            },
            max_salary = 4000,
            promotion_chance = 0.7,
            benefits = {
                "sabbatical_year", "veiculo_empresa_premium", "stock_options",
                "viagens_internacionais", "consultoria_privada"
            },
            exclusive_opportunities = {
                "catedratico", "membro_conselho_administracao", "perito_tribunal"
            }
        }
    },

    -- Job requirements system
    job_requirements = {
        medico = {
            required_education = "mestrado",
            required_specialty = "medicina",
            license_needed = "ordem_medicos",
            salary_range = {2500, 4500},
            description = "Requer Mestrado em Medicina + Ordem dos Médicos"
        },
        professor_universitario = {
            required_education = "doutoramento",
            salary_range = {2800, 4200},
            description = "Requer Doutoramento na área de ensino"
        },
        engenheiro = {
            required_education = "mestrado",
            required_specialty = "engenharia",
            license_needed = "ordem_engenheiros",
            salary_range = {1800, 3200},
            description = "Requer Mestrado em Engenharia + Ordem dos Engenheiros"
        },
        programador_senior = {
            required_education = "mestrado",
            alternative_experience = 5, -- 5 years experience can substitute
            salary_range = {2200, 3500},
            description = "Mestrado OU 5 anos de experiência comprovada"
        },
        vendedor = {
            required_education = "sem_curso",
            salary_range = {760, 1200},
            description = "Sem requisitos académicos específicos"
        },
        gestor = {
            required_education = "mestrado",
            required_specialty = "gestao_economia",
            salary_range = {2000, 3800},
            description = "Mestrado em Gestão, Economia ou MBA"
        }
    }
}

-- Dynamic job eligibility system
function CareerSystem.CheckJobEligibility(playerId, jobName)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    -- Get player's education from database
    local result = MySQL.query.await('SELECT * FROM pt_education_students WHERE citizenid = ? ORDER BY created_date DESC LIMIT 1', {
        Player.PlayerData.citizenid
    })
    
    local player_education = "sem_curso"
    local education_specialty = nil
    local experience_years = 0
    
    if result[1] then
        local student_data = json.decode(result[1].student_data)
        player_education = student_data.level
        education_specialty = student_data.specialty
        experience_years = CalculateExperience(Player.PlayerData.citizenid, jobName)
    end
    
    local job_req = CareerSystem.job_requirements[jobName]
    if not job_req then
        return true, "Emprego sem requisitos específicos"
    end
    
    -- Check education requirements
    local education_levels = {"sem_curso", "licenciatura", "mestrado", "doutoramento"}
    local player_level = GetEducationLevel(player_education)
    local required_level = GetEducationLevel(job_req.required_education)
    
    if player_level < required_level then
        -- Check if experience can substitute
        if job_req.alternative_experience and experience_years >= job_req.alternative_experience then
            return true, string.format("Qualificado por experiência (%d anos)", experience_years)
        end
        
        return false, string.format("Requer %s (tem: %s)", job_req.required_education, player_education)
    end
    
    -- Check specialty requirements
    if job_req.required_specialty and education_specialty ~= job_req.required_specialty then
        return false, string.format("Requer especialidade em %s", job_req.required_specialty)
    end
    
    -- Check professional licenses
    if job_req.license_needed then
        local has_license = CheckProfessionalLicense(Player.PlayerData.citizenid, job_req.license_needed)
        if not has_license then
            return false, string.format("Requer licença: %s", job_req.license_needed)
        end
    end
    
    return true, "Qualificado para o cargo"
end

function GetEducationLevel(education)
    local levels = {sem_curso = 1, licenciatura = 2, mestrado = 3, doutoramento = 4}
    return levels[education] or 1
end

function CalculateExperience(citizenid, jobName)
    -- Calculate years of experience in similar jobs
    local result = MySQL.query.await('SELECT * FROM pt_job_contracts WHERE citizenid = ? AND job_sector = ?', {
        citizenid, GetJobSector(jobName)
    })
    
    local total_months = 0
    for _, contract in ipairs(result) do
        local contract_data = json.decode(contract.contract_data)
        local start_date = contract_data.start_date
        local end_date = contract_data.end_date or os.time()
        total_months = total_months + ((end_date - start_date) / (30 * 24 * 60 * 60))
    end
    
    return math.floor(total_months / 12) -- Convert to years
end

-- Salary calculation with education bonuses
function CareerSystem.CalculateJobSalary(jobName, education_level, experience_years)
    local job_req = CareerSystem.job_requirements[jobName]
    if not job_req then return 760 end -- Minimum wage fallback
    
    local base_salary = (job_req.salary_range[1] + job_req.salary_range[2]) / 2
    local education_data = CareerSystem.education_benefits[education_level]
    
    if education_data then
        base_salary = base_salary * education_data.salary_multiplier
    end
    
    -- Experience bonus (2% per year, max 20%)
    local experience_bonus = math.min(0.20, experience_years * 0.02)
    base_salary = base_salary * (1 + experience_bonus)
    
    return math.floor(base_salary)
end

return CareerSystem
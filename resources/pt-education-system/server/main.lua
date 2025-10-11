-- 🇵🇹 Portuguese Education System
-- Complete Portuguese educational structure from básico to superior

local QBCore = exports['qb-core']:GetCoreObject()

-- Portuguese educational system structure
local EducationSystem = {
    -- Real Portuguese education levels
    niveis_ensino = {
        pre_escolar = {
            name = "Ensino Pré-Escolar",
            age_range = {3, 5},
            duration_years = 3,
            compulsory = false,
            cost_public = 0,
            cost_private = 300 -- monthly
        },
        basico_1ciclo = {
            name = "1º Ciclo do Ensino Básico",
            age_range = {6, 9},
            duration_years = 4,
            compulsory = true,
            subjects = {"português", "matemática", "estudo_meio", "expressões"},
            cost_public = 0,
            cost_private = 250
        },
        basico_2ciclo = {
            name = "2º Ciclo do Ensino Básico", 
            age_range = {10, 11},
            duration_years = 2,
            compulsory = true,
            subjects = {"português", "matemática", "inglês", "história", "geografia", "ciências", "educação_física"},
            cost_public = 0,
            cost_private = 280
        },
        basico_3ciclo = {
            name = "3º Ciclo do Ensino Básico",
            age_range = {12, 14},
            duration_years = 3,
            compulsory = true,
            subjects = {"português", "matemática", "inglês", "francês", "história", "geografia", "ciências", "físico_química", "educação_física"},
            exams = {"português", "matemática"},
            cost_public = 0,
            cost_private = 320
        },
        secundario = {
            name = "Ensino Secundário",
            age_range = {15, 17},
            duration_years = 3,
            compulsory = true,
            tracks = {
                ciencias_tecnologias = {
                    name = "Ciências e Tecnologias",
                    subjects = {"português", "matemática_A", "física_química", "biologia_geologia", "inglês"},
                    exam_subjects = {"português", "matemática_A"}
                },
                ciencias_socioeconomicas = {
                    name = "Ciências Socioeconómicas", 
                    subjects = {"português", "matemática_A", "economia_A", "geografia_A", "inglês"},
                    exam_subjects = {"português", "matemática_A"}
                },
                linguas_humanidades = {
                    name = "Línguas e Humanidades",
                    subjects = {"português", "história_A", "geografia_A", "filosofia", "inglês"},
                    exam_subjects = {"português", "história_A"}
                },
                artes_visuais = {
                    name = "Artes Visuais",
                    subjects = {"português", "desenho_A", "história_cultura_artes", "matemática_B"},
                    exam_subjects = {"português", "desenho_A"}
                }
            },
            cost_public = 0,
            cost_private = 400
        },
        superior = {
            name = "Ensino Superior",
            types = {
                licenciatura = {
                    name = "Licenciatura",
                    duration_years = 3,
                    ects = 180,
                    cost_public = 697, -- yearly propina
                    cost_private = 3500
                },
                mestrado = {
                    name = "Mestrado",
                    duration_years = 2,
                    ects = 120,
                    cost_public = 697,
                    cost_private = 4500
                },
                doutoramento = {
                    name = "Doutoramento",
                    duration_years = 4,
                    ects = 240,
                    cost_public = 697,
                    cost_private = 6000
                }
            }
        }
    },
    
    -- Real Portuguese universities
    universidades = {
        {
            name = "Universidade de Lisboa",
            location = "Lisboa",
            type = "public",
            ranking_national = 1,
            founded = 1288,
            faculties = {
                "Medicina", "Direito", "Letras", "Ciências", "Psicologia", 
                "Farmácia", "Medicina Dentária", "Motricidade Humana"
            },
            famous_alumni = {"Egas Moniz", "António Guterres"}
        },
        {
            name = "Universidade do Porto",
            location = "Porto", 
            type = "public",
            ranking_national = 2,
            founded = 1911,
            faculties = {
                "Engenharia", "Medicina", "Economia", "Letras", "Ciências",
                "Psicologia", "Desporto", "Nutrição", "Belas Artes"
            }
        },
        {
            name = "Universidade de Coimbra",
            location = "Coimbra",
            type = "public", 
            ranking_national = 3,
            founded = 1290,
            faculties = {
                "Medicina", "Direito", "Letras", "Ciências e Tecnologia",
                "Psicologia", "Farmácia", "Economia"
            },
            unesco_heritage = true
        },
        {
            name = "Universidade Nova de Lisboa",
            location = "Lisboa",
            type = "public",
            ranking_national = 4,
            founded = 1973,
            faculties = {
                "Ciências e Tecnologia", "Economia", "Direito", "Ciências Médicas",
                "Ciências Sociais e Humanas"
            }
        },
        {
            name = "Universidade Católica Portuguesa",
            location = "Lisboa/Porto",
            type = "private",
            ranking_national = 5,
            founded = 1967,
            faculties = {
                "Teologia", "Direito", "Economia e Gestão", "Ciências Humanas",
                "Biotecnologia", "Medicina"
            }
        }
    },
    
    -- Portuguese grading system
    grading = {
        basico = {
            scale = {1, 5},
            levels = {
                [1] = "Insuficiente",
                [2] = "Insuficiente", 
                [3] = "Suficiente",
                [4] = "Bom",
                [5] = "Muito Bom"
            },
            pass_grade = 3
        },
        secundario = {
            scale = {0, 20},
            levels = {
                {min = 0, max = 9, level = "Insuficiente"},
                {min = 10, max = 13, level = "Suficiente"},
                {min = 14, max = 17, level = "Bom"},
                {min = 18, max = 20, level = "Muito Bom"}
            },
            pass_grade = 10
        },
        superior = {
            scale = {0, 20},
            pass_grade = 10,
            levels = {
                {min = 10, max = 13, level = "Suficiente"},
                {min = 14, max = 15, level = "Bom"},
                {min = 16, max = 17, level = "Muito Bom"},
                {min = 18, max = 20, level = "Excelente"}
            }
        }
    },
    
    -- Portuguese academic calendar
    calendario = {
        ano_letivo = {
            inicio = "setembro",
            fim = "junho"
        },
        periodos = {
            {
                nome = "1º Período",
                inicio = {month = 9, day = 15},
                fim = {month = 12, day = 15}
            },
            {
                nome = "2º Período", 
                inicio = {month = 1, day = 3},
                fim = {month = 3, day = 25}
            },
            {
                nome = "3º Período",
                inicio = {month = 4, day = 15},
                fim = {month = 6, day = 15}
            }
        },
        ferias = {
            natal = {inicio = {month = 12, day = 16}, fim = {month = 1, day = 2}},
            carnaval = {duration = 3}, -- 3 days in February/March
            pascoa = {duration = 8}, -- Easter holidays
            verao = {inicio = {month = 6, day = 16}, fim = {month = 9, day = 14}}
        }
    }
}

-- Student management system
local StudentSystem = {}
local ActiveStudents = {}

function StudentSystem.RegisterStudent(playerId, level, institution)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    -- Check age requirements
    local age = CalculateAge(Player.PlayerData.charinfo.birthdate)
    local level_data = EducationSystem.niveis_ensino[level]
    
    if not level_data then
        TriggerClientEvent('QBCore:Notify', playerId, "❌ Nível de ensino inválido!", "error")
        return false
    end
    
    if age < level_data.age_range[1] or age > level_data.age_range[2] + 5 then
        TriggerClientEvent('QBCore:Notify', playerId, 
            string.format("❌ Idade inadequada para %s!", level_data.name), "error")
        return false
    end
    
    -- Generate student number
    local numero_estudante = StudentSystem.GenerateStudentNumber(level)
    
    local student_data = {
        numero_estudante = numero_estudante,
        name = Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname,
        citizenid = Player.PlayerData.citizenid,
        level = level,
        institution = institution,
        academic_year = GetCurrentAcademicYear(),
        enrollment_date = os.time(),
        grades = {},
        subjects = level_data.subjects or {},
        attendance = 100,
        behavior_points = 0,
        achievements = {},
        tuition_paid = false
    }
    
    ActiveStudents[playerId] = student_data
    
    -- Calculate tuition cost
    local cost = institution == "public" and level_data.cost_public or level_data.cost_private
    
    if cost > 0 then
        TriggerClientEvent('QBCore:Notify', playerId, 
            string.format("📚 Matrícula: €%.2f. Pague na secretaria!", cost), "info")
    end
    
    -- Save to database
    MySQL.insert('INSERT INTO pt_education_students (citizenid, numero_estudante, student_data, created_at) VALUES (?, ?, ?, ?)', {
        Player.PlayerData.citizenid,
        numero_estudante,
        json.encode(student_data),
        os.date('%Y-%m-%d %H:%M:%S')
    })
    
    TriggerClientEvent('QBCore:Notify', playerId, 
        string.format("🎓 Matriculado em %s!\nNúmero: %s", level_data.name, numero_estudante), "success")
    
    return student_data
end

function StudentSystem.GenerateStudentNumber(level)
    local year = os.date("%Y")
    local level_code = string.sub(level, 1, 2):upper()
    local sequence = math.random(1000, 9999)
    return year .. level_code .. sequence
end

function GetCurrentAcademicYear()
    local year = tonumber(os.date("%Y"))
    local month = tonumber(os.date("%m"))
    
    if month >= 9 then
        return year .. "/" .. (year + 1)
    else
        return (year - 1) .. "/" .. year
    end
end

function CalculateAge(birthdate)
    -- Simple age calculation from birthdate string
    local birth_year = tonumber(string.sub(birthdate, 1, 4))
    local current_year = tonumber(os.date("%Y"))
    return current_year - birth_year
end

-- Academic performance system
local AcademicSystem = {}

function AcademicSystem.TakeExam(playerId, subject, difficulty)
    local student = ActiveStudents[playerId]
    if not student then
        TriggerClientEvent('QBCore:Notify', playerId, "❌ Não está matriculado!", "error")
        return false
    end
    
    -- Simulate exam based on attendance and previous performance
    local base_score = math.random(8, 16)
    local attendance_bonus = (student.attendance / 100) * 4
    local behavior_penalty = student.behavior_points * 0.1
    
    local final_score = math.max(0, math.min(20, base_score + attendance_bonus - behavior_penalty))
    
    -- Determine grade level
    local grade_system = EducationSystem.grading[student.level] or EducationSystem.grading.secundario
    local grade_level = "Insuficiente"
    
    if student.level == "secundario" or student.level == "superior" then
        for _, level in ipairs(grade_system.levels) do
            if final_score >= level.min and final_score <= level.max then
                grade_level = level.level
                break
            end
        end
    else
        grade_level = grade_system.levels[math.floor(final_score / 4) + 1] or "Insuficiente"
    end
    
    -- Record grade
    if not student.grades[subject] then
        student.grades[subject] = {}
    end
    
    table.insert(student.grades[subject], {
        score = final_score,
        level = grade_level,
        date = os.time(),
        type = "exam"
    })
    
    local passed = final_score >= grade_system.pass_grade
    
    TriggerClientEvent('QBCore:Notify', playerId, 
        string.format("📝 Exame de %s\nNota: %.1f (%s)\n%s", 
            subject, final_score, grade_level, passed and "✅ APROVADO" or "❌ REPROVADO"), 
        passed and "success" or "error", 8000)
    
    return {
        score = final_score,
        level = grade_level,
        passed = passed
    }
end

function AcademicSystem.AttendClass(playerId, subject)
    local student = ActiveStudents[playerId]
    if not student then return false end
    
    -- Improve attendance and give small knowledge boost
    student.attendance = math.min(100, student.attendance + 0.5)
    
    -- Random events during class
    local events = {
        "participated_actively",
        "helped_colleague", 
        "disrupted_class",
        "excellent_answer",
        "normal_class"
    }
    
    local event = events[math.random(#events)]
    
    if event == "participated_actively" then
        student.behavior_points = math.max(0, student.behavior_points - 1)
        TriggerClientEvent('QBCore:Notify', playerId, "🌟 Participação ativa reconhecida!", "success")
    elseif event == "disrupted_class" then
        student.behavior_points = student.behavior_points + 1
        TriggerClientEvent('QBCore:Notify', playerId, "⚠️ Comportamento inadequado registado!", "error")
    elseif event == "excellent_answer" then
        TriggerClientEvent('QBCore:Notify', playerId, "🧠 Resposta excelente! +Conhecimento", "success")
    end
    
    return event
end

-- University application system
local UniversitySystem = {}

function UniversitySystem.ApplyToUniversity(playerId, university_name, course, previous_grades)
    local student = ActiveStudents[playerId]
    if not student then
        TriggerClientEvent('QBCore:Notify', playerId, "❌ Precisa de completar o ensino secundário!", "error")
        return false
    end
    
    if student.level ~= "secundario" then
        TriggerClientEvent('QBCore:Notify', playerId, "❌ Só pode candidatar-se após o 12º ano!", "error")
        return false
    end
    
    -- Calculate admission score based on secondary school grades
    local admission_score = UniversitySystem.CalculateAdmissionScore(previous_grades)
    local university = GetUniversityByName(university_name)
    
    if not university then
        TriggerClientEvent('QBCore:Notify', playerId, "❌ Universidade não encontrada!", "error")
        return false
    end
    
    -- Simulate competitive admission
    local course_competition = math.random(12, 18) -- Minimum score for course
    local admitted = admission_score >= course_competition
    
    local application = {
        university = university_name,
        course = course,
        admission_score = admission_score,
        required_score = course_competition,
        admitted = admitted,
        application_date = os.time(),
        academic_year = GetCurrentAcademicYear()
    }
    
    if admitted then
        -- Create university student record
        local university_student = {
            university = university_name,
            course = course,
            student_number = "20" .. os.date("%y") .. math.random(10000, 99999),
            admission_score = admission_score,
            current_year = 1,
            ects_completed = 0,
            gpa = 0,
            tuition_fee = university.type == "public" and 697 or 3500
        }
        
        student.university_data = university_student
        
        TriggerClientEvent('QBCore:Notify', playerId, 
            string.format("🎓 ACEITE na %s!\nCurso: %s\nNota de candidatura: %.1f\nPropina: €%.2f", 
                university_name, course, admission_score, university_student.tuition_fee), 
            "success", 10000)
    else
        TriggerClientEvent('QBCore:Notify', playerId, 
            string.format("❌ NÃO ACEITE na %s\nNota necessária: %.1f\nSua nota: %.1f", 
                university_name, course_competition, admission_score), 
            "error", 8000)
    end
    
    return application
end

function UniversitySystem.CalculateAdmissionScore(grades)
    -- Portuguese university admission formula simulation
    local total_score = 0
    local subject_count = 0
    
    for subject, grade_list in pairs(grades) do
        if #grade_list > 0 then
            local avg_grade = 0
            for _, grade in ipairs(grade_list) do
                avg_grade = avg_grade + grade.score
            end
            avg_grade = avg_grade / #grade_list
            total_score = total_score + avg_grade
            subject_count = subject_count + 1
        end
    end
    
    return subject_count > 0 and (total_score / subject_count) or 0
end

function GetUniversityByName(name)
    for _, university in ipairs(EducationSystem.universidades) do
        if university.name == name then
            return university
        end
    end
    return nil
end

-- Scholarship system
local ScholarshipSystem = {}

function ScholarshipSystem.ApplyForScholarship(playerId, scholarship_type)
    local student = ActiveStudents[playerId]
    if not student then return false end
    
    local scholarships = {
        merit = {
            name = "Bolsa de Mérito",
            requirements = {min_gpa = 16, min_attendance = 95},
            amount = 1500,
            duration_months = 10
        },
        social = {
            name = "Bolsa Social",
            requirements = {max_family_income = 15000},
            amount = 2500,
            duration_months = 10
        },
        research = {
            name = "Bolsa de Investigação",
            requirements = {min_level = "superior", min_gpa = 15},
            amount = 800,
            duration_months = 12
        }
    }
    
    local scholarship = scholarships[scholarship_type]
    if not scholarship then return false end
    
    -- Check requirements (simplified)
    local eligible = true
    local avg_grade = CalculateAverageGrade(student.grades)
    
    if scholarship.requirements.min_gpa and avg_grade < scholarship.requirements.min_gpa then
        eligible = false
    end
    
    if scholarship.requirements.min_attendance and student.attendance < scholarship.requirements.min_attendance then
        eligible = false
    end
    
    if eligible then
        student.scholarship = scholarship
        TriggerClientEvent('QBCore:Notify', playerId, 
            string.format("🏆 %s aprovada!\nValor: €%d por mês", 
                scholarship.name, scholarship.amount), "success")
        return true
    else
        TriggerClientEvent('QBCore:Notify', playerId, 
            string.format("❌ Não cumpre os requisitos para %s", scholarship.name), "error")
        return false
    end
end

function CalculateAverageGrade(grades)
    local total = 0
    local count = 0
    
    for subject, grade_list in pairs(grades) do
        for _, grade in ipairs(grade_list) do
            total = total + grade.score
            count = count + 1
        end
    end
    
    return count > 0 and (total / count) or 0
end

-- Export functions
exports('RegisterStudent', StudentSystem.RegisterStudent)
exports('TakeExam', AcademicSystem.TakeExam)
exports('AttendClass', AcademicSystem.AttendClass)
exports('ApplyToUniversity', UniversitySystem.ApplyToUniversity)
exports('ApplyForScholarship', ScholarshipSystem.ApplyForScholarship)

-- Initialize education system
CreateThread(function()
    print("🇵🇹 Sistema de Educação Português carregado!")
    print("🎓 Do pré-escolar ao ensino superior")
    print("🏫 Universidades portuguesas reais")
    print("📚 Sistema de notas português")
    print("🏆 Bolsas de estudo disponíveis")
end)

-- Register events
RegisterNetEvent('pt-education:registerStudent', function(level, institution)
    local src = source
    StudentSystem.RegisterStudent(src, level, institution)
end)

RegisterNetEvent('pt-education:takeExam', function(subject, difficulty)
    local src = source
    AcademicSystem.TakeExam(src, subject, difficulty)
end)

RegisterNetEvent('pt-education:applyUniversity', function(university, course, grades)
    local src = source
    UniversitySystem.ApplyToUniversity(src, university, course, grades)
end)
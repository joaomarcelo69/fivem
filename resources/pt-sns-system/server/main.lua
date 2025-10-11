-- 🇵🇹 Portuguese National Health Service (SNS) System
-- Realistic Portuguese healthcare system simulation

local QBCore = exports['qb-core']:GetCoreObject()

-- Portuguese SNS structure
local SNSSystem = {
    -- Real Portuguese hospitals
    hospitais = {
        {
            name = "Hospital de Santa Maria",
            location = "Lisboa",
            type = "central",
            specialties = {"cardiologia", "neurologia", "oncologia", "urgencias"},
            coords = {x = 295.8, y = -584.2, z = 43.3},
            waiting_time = {min = 30, max = 180}, -- minutes
            capacity = 800
        },
        {
            name = "Hospital de São João",
            location = "Porto", 
            type = "central",
            specialties = {"cardiologia", "ortopedia", "pediatria", "urgencias"},
            coords = {x = -498.7, y = -336.5, z = 34.5},
            waiting_time = {min = 45, max = 210},
            capacity = 1200
        },
        {
            name = "Centro Hospitalar Universitário de Coimbra",
            location = "Coimbra",
            type = "universitario",
            specialties = {"neurologia", "psiquiatria", "medicina_interna", "urgencias"},
            coords = {x = 1839.6, y = 3672.2, z = 34.3},
            waiting_time = {min = 25, max = 150},
            capacity = 600
        },
        {
            name = "Hospital Garcia de Orta",
            location = "Almada",
            type = "distrital",
            specialties = {"urgencias", "ortopedia", "ginecologia"},
            coords = {x = -724.5, y = -893.2, z = 24.3},
            waiting_time = {min = 60, max = 240},
            capacity = 400
        }
    },
    
    -- Portuguese healthcare procedures and costs
    procedimentos = {
        consulta_medicina_geral = {
            name = "Consulta de Medicina Geral e Familiar",
            sns_price = 4.50, -- Taxa moderadora
            private_price = 60.00,
            duration = 20, -- minutes
            specialty = "medicina_geral"
        },
        consulta_cardiologia = {
            name = "Consulta de Cardiologia", 
            sns_price = 7.00,
            private_price = 120.00,
            duration = 30,
            specialty = "cardiologia"
        },
        exame_sangue = {
            name = "Análises Clínicas",
            sns_price = 3.00,
            private_price = 25.00,
            duration = 10,
            specialty = "patologia"
        },
        raio_x = {
            name = "Radiografia",
            sns_price = 6.00,
            private_price = 45.00,
            duration = 15,
            specialty = "radiologia"
        },
        ecg = {
            name = "Eletrocardiograma",
            sns_price = 5.00,
            private_price = 40.00,
            duration = 15,
            specialty = "cardiologia"
        },
        urgencia = {
            name = "Atendimento de Urgência",
            sns_price = 20.00,
            private_price = 150.00,
            duration = 45,
            specialty = "urgencias"
        },
        cirurgia_menor = {
            name = "Cirurgia de Ambulatório",
            sns_price = 75.00,
            private_price = 800.00,
            duration = 120,
            specialty = "cirurgia"
        }
    },
    
    -- Portuguese prescription medicines
    medicamentos = {
        paracetamol = {
            name = "Paracetamol 500mg",
            comparticipacao = 0.69, -- 69% comparticipação
            pvp = 3.50,
            prescription_needed = false
        },
        ibuprofeno = {
            name = "Ibuprofeno 400mg",
            comparticipacao = 0.69,
            pvp = 4.20,
            prescription_needed = false
        },
        omeprazol = {
            name = "Omeprazol 20mg",
            comparticipacao = 0.90, -- 90% comparticipação
            pvp = 12.50,
            prescription_needed = true
        },
        atorvastatina = {
            name = "Atorvastatina 20mg",
            comparticipacao = 0.37, -- 37% comparticipação
            pvp = 8.90,
            prescription_needed = true
        },
        insulina = {
            name = "Insulina Glargina",
            comparticipacao = 0.95, -- 95% comparticipação
            pvp = 45.00,
            prescription_needed = true
        }
    },
    
    -- Portuguese health card system
    cartao_cidadao = {
        benefits = {
            sns_access = true,
            emergency_priority = false,
            prescription_discount = true
        }
    },
    
    -- ADSE (public servants health)
    adse = {
        coverage = 0.95, -- 95% coverage
        annual_fee = 120.00,
        benefits = {
            private_hospitals = true,
            no_waiting_lists = true,
            premium_treatments = true
        }
    }
}

-- Patient management system
local PatientSystem = {}
local ActivePatients = {}
local WaitingLists = {}

function PatientSystem.RegisterPatient(playerId, hospital_id)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    local hospital = SNSSystem.hospitais[hospital_id]
    if not hospital then return false end
    
    -- Check if patient already registered
    if ActivePatients[playerId] then
        TriggerClientEvent('QBCore:Notify', playerId, "❌ Já está registado no sistema!", "error")
        return false
    end
    
    -- Generate Portuguese health number (Número de Utente)
    local numero_utente = PatientSystem.GenerateNumeroUtente()
    
    local patient_data = {
        numero_utente = numero_utente,
        nome = Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname,
        citizenid = Player.PlayerData.citizenid,
        hospital_atual = hospital.name,
        data_registo = os.time(),
        historico_medico = {},
        prescricoes_ativas = {},
        seguros = {
            sns = true,
            adse = false,
            privado = nil
        }
    }
    
    ActivePatients[playerId] = patient_data
    
    -- Save to database
    MySQL.insert('INSERT INTO pt_sns_patients (citizenid, numero_utente, patient_data, created_at) VALUES (?, ?, ?, ?)', {
        Player.PlayerData.citizenid,
        numero_utente,
        json.encode(patient_data),
        os.date('%Y-%m-%d %H:%M:%S')
    })
    
    TriggerClientEvent('QBCore:Notify', playerId, 
        string.format("✅ Registado no SNS! Número de Utente: %s", numero_utente), "success")
    
    return patient_data
end

function PatientSystem.GenerateNumeroUtente()
    -- Portuguese health number format: 123456789
    local numero = ""
    for i = 1, 9 do
        numero = numero .. math.random(0, 9)
    end
    return numero
end

function PatientSystem.ScheduleAppointment(playerId, procedure, specialty, urgent)
    local patient = ActivePatients[playerId]
    if not patient then
        TriggerClientEvent('QBCore:Notify', playerId, "❌ Registe-se primeiro no SNS!", "error")
        return false
    end
    
    local procedure_data = SNSSystem.procedimentos[procedure]
    if not procedure_data then return false end
    
    -- Calculate waiting time based on urgency and hospital capacity
    local base_wait = urgent and 30 or 1440 -- 30 min urgent, 24h normal (in minutes)
    local hospital_factor = math.random(1, 3) -- Hospital load factor
    local waiting_time = base_wait * hospital_factor
    
    local appointment = {
        procedure = procedure,
        procedure_name = procedure_data.name,
        specialty = specialty,
        scheduled_time = os.time() + (waiting_time * 60),
        waiting_time_minutes = waiting_time,
        priority = urgent and "urgent" or "normal",
        cost = procedure_data.sns_price,
        status = "scheduled"
    }
    
    -- Add to patient's appointments
    if not patient.consultas then
        patient.consultas = {}
    end
    table.insert(patient.consultas, appointment)
    
    -- Add to waiting list
    if not WaitingLists[specialty] then
        WaitingLists[specialty] = {}
    end
    table.insert(WaitingLists[specialty], {
        player_id = playerId,
        appointment = appointment
    })
    
    TriggerClientEvent('QBCore:Notify', playerId, 
        string.format("📅 Consulta marcada! %s\n⏰ Tempo de espera: %d minutos\n💰 Taxa: €%.2f", 
            procedure_data.name, waiting_time, procedure_data.sns_price), "info", 8000)
    
    return appointment
end

-- Medical treatment system
local TreatmentSystem = {}

function TreatmentSystem.PerformTreatment(playerId, procedure, doctor_id)
    local patient = ActivePatients[playerId]
    if not patient then return false end
    
    local procedure_data = SNSSystem.procedimentos[procedure]
    if not procedure_data then return false end
    
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return false end
    
    -- Charge patient
    local cost = procedure_data.sns_price
    if Patient.Functions.RemoveMoney('cash', cost) or Player.Functions.RemoveMoney('bank', cost) then
        
        -- Generate medical report
        local report = {
            procedure = procedure,
            procedure_name = procedure_data.name,
            date = os.time(),
            doctor_id = doctor_id,
            cost = cost,
            diagnosis = TreatmentSystem.GenerateDiagnosis(procedure),
            treatment = TreatmentSystem.GenerateTreatment(procedure),
            follow_up = procedure_data.duration > 60 -- Follow-up for longer procedures
        }
        
        -- Add to patient's medical history
        table.insert(patient.historico_medico, report)
        
        -- Update database
        MySQL.update('UPDATE pt_sns_patients SET patient_data = ? WHERE citizenid = ?', {
            json.encode(patient),
            Player.PlayerData.citizenid
        })
        
        TriggerClientEvent('QBCore:Notify', playerId, 
            string.format("🏥 Tratamento concluído: %s\n💰 Custo: €%.2f", 
                procedure_data.name, cost), "success")
        
        return report
    else
        TriggerClientEvent('QBCore:Notify', playerId, "❌ Dinheiro insuficiente para o tratamento!", "error")
        return false
    end
end

function TreatmentSystem.GenerateDiagnosis(procedure)
    local diagnoses = {
        consulta_medicina_geral = {
            "Estado geral de saúde satisfatório",
            "Hipertensão arterial ligeira",
            "Stress e ansiedade",
            "Gripe sazonal"
        },
        consulta_cardiologia = {
            "Função cardíaca normal",
            "Arritmia ligeira",
            "Hipertensão arterial",
            "Necessário controlo regular"
        },
        urgencia = {
            "Ferimento superficial",
            "Contusão ligeira",
            "Dor abdominal inespecífica",
            "Cefaleia tensional"
        }
    }
    
    local procedure_diagnoses = diagnoses[procedure] or {"Exame normal"}
    return procedure_diagnoses[math.random(#procedure_diagnoses)]
end

function TreatmentSystem.GenerateTreatment(procedure)
    local treatments = {
        consulta_medicina_geral = {
            "Repouso e hidratação",
            "Paracetamol 1g 3x/dia",
            "Consulta de seguimento em 1 mês",
            "Análises de controlo"
        },
        consulta_cardiologia = {
            "Medicação anti-hipertensiva",
            "Dieta pobre em sal",
            "Exercício físico moderado",
            "ECG de controlo em 6 meses"
        },
        urgencia = {
            "Penso e desinfecção",
            "Anti-inflamatório",
            "Repouso por 24h",
            "Retornar se agravar"
        }
    }
    
    local procedure_treatments = treatments[procedure] or {"Observação clínica"}
    return procedure_treatments[math.random(#procedure_treatments)]
end

-- Prescription system
local PrescriptionSystem = {}

function PrescriptionSystem.CreatePrescription(playerId, medicamentos, doctor_id)
    local patient = ActivePatients[playerId]
    if not patient then return false end
    
    local prescription = {
        id = "REC" .. os.time() .. math.random(100, 999),
        date = os.time(),
        doctor_id = doctor_id,
        patient_numero_utente = patient.numero_utente,
        medicamentos = {},
        valid_until = os.time() + (30 * 24 * 60 * 60), -- 30 days validity
        status = "active"
    }
    
    local total_cost = 0
    local total_comparticipacao = 0
    
    for _, med_code in ipairs(medicamentos) do
        local med_data = SNSSystem.medicamentos[med_code]
        if med_data then
            local med_cost = med_data.pvp
            local comparticipacao_value = med_cost * med_data.comparticipacao
            local patient_cost = med_cost - comparticipacao_value
            
            table.insert(prescription.medicamentos, {
                name = med_data.name,
                pvp = med_cost,
                comparticipacao = comparticipacao_value,
                patient_cost = patient_cost,
                quantity = 1
            })
            
            total_cost = total_cost + patient_cost
            total_comparticipacao = total_comparticipacao + comparticipacao_value
        end
    end
    
    prescription.total_cost = total_cost
    prescription.total_comparticipacao = total_comparticipacao
    
    -- Add to patient's active prescriptions
    table.insert(patient.prescricoes_ativas, prescription)
    
    TriggerClientEvent('QBCore:Notify', playerId, 
        string.format("💊 Receita médica criada!\nID: %s\n💰 Custo: €%.2f (Comparticipação: €%.2f)", 
            prescription.id, total_cost, total_comparticipacao), "success", 8000)
    
    return prescription
end

-- Emergency system
local EmergencySystem = {}

function EmergencySystem.CallINEM(coords, emergency_type)
    -- INEM (Portuguese emergency service) response
    local response_time = math.random(8, 15) -- 8-15 minutes realistic response
    
    TriggerClientEvent('QBCore:Notify', -1, 
        string.format("🚑 INEM a caminho! Tempo estimado: %d minutos", response_time), 
        "info", 5000)
    
    -- Spawn ambulance
    CreateThread(function()
        Wait(response_time * 1000) -- Convert to milliseconds
        
        local ambulance_model = GetHashKey("ambulance")
        RequestModel(ambulance_model)
        while not HasModelLoaded(ambulance_model) do
            Wait(1)
        end
        
        local ambulance = CreateVehicle(ambulance_model, coords.x + 10, coords.y + 10, coords.z, 0.0, true, false)
        
        -- Spawn paramedics
        local paramedic_model = GetHashKey("s_m_m_paramedic_01")
        RequestModel(paramedic_model)
        while not HasModelLoaded(paramedic_model) do
            Wait(1)
        end
        
        local paramedic1 = CreatePed(4, paramedic_model, coords.x + 5, coords.y + 5, coords.z, 0.0, true, false)
        local paramedic2 = CreatePed(4, paramedic_model, coords.x + 7, coords.y + 7, coords.z, 0.0, true, false)
        
        print("🚑 INEM chegou ao local!")
    end)
    
    return response_time
end

-- Export functions
exports('RegisterPatient', PatientSystem.RegisterPatient)
exports('ScheduleAppointment', PatientSystem.ScheduleAppointment)
exports('PerformTreatment', TreatmentSystem.PerformTreatment)
exports('CreatePrescription', PrescriptionSystem.CreatePrescription)
exports('CallINEM', EmergencySystem.CallINEM)

-- Initialize SNS system
CreateThread(function()
    print("🇵🇹 Sistema Nacional de Saúde (SNS) carregado!")
    print("🏥 Hospitais portugueses disponíveis")
    print("💊 Sistema de receitas e medicamentos")
    print("🚑 INEM - Emergência médica")
    print("📋 Número de utente automático")
end)

-- Register events
RegisterNetEvent('pt-sns:registerPatient', function(hospital_id)
    local src = source
    PatientSystem.RegisterPatient(src, hospital_id)
end)

RegisterNetEvent('pt-sns:scheduleAppointment', function(procedure, specialty, urgent)
    local src = source
    PatientSystem.ScheduleAppointment(src, procedure, specialty, urgent)
end)

RegisterNetEvent('pt-sns:callEmergency', function(coords, emergency_type)
    EmergencySystem.CallINEM(coords, emergency_type)
end)
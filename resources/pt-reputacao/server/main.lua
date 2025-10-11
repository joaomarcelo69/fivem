local QBCore = exports['qb-core']:GetCoreObject()
local Reputacao = {}
Reputacao.Data = {}

-- Adicionar reputação
function Reputacao.Adicionar(citizenid, valor, motivo)
    Reputacao.Data[citizenid] = (Reputacao.Data[citizenid] or 0) + valor
    -- Log e integração futura
    print('[REPUTAÇÃO] '..citizenid..' alterada em '..valor..' ('..(motivo or 'motivo desconhecido')..')')
end

-- Obter reputação
function Reputacao.Obter(citizenid)
    return Reputacao.Data[citizenid] or 0
end

-- Export para outros scripts
exports('Adicionar', Reputacao.Adicionar)
exports('Obter', Reputacao.Obter)

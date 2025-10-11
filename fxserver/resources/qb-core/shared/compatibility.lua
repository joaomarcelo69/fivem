-- Enhanced QBCore Compatibility Layer
-- Ensures perfect compatibility between QBCore and Portuguese resources

if not QBCore then
    QBCore = {}
end

-- Global QBCore object
_G.QBCore = QBCore

-- Compatibility exports
if IsDuplicityVersion() then
    -- Server-side exports
    exports('GetCoreObject', function()
        return QBCore
    end)
    
    exports('GetQBCore', function()
        return QBCore
    end)
else
    -- Client-side exports
    exports('GetCoreObject', function()
        return QBCore
    end)
    
    exports('GetQBCore', function()
        return QBCore
    end)
end

print('^2[QBCore Compatibility] ^7Enhanced compatibility layer loaded!')
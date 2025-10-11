-- Locale System Fix for FiveM Server
-- Ensures all resources have proper locale support

if not Locale then
    Locale = {}
    
    function Locale:t(str, ...)
        if type(str) == 'string' then
            return string.format(str, ...)
        end
        return str or ''
    end
    
    function Locale:format(str, vars)
        if type(str) ~= 'string' then return str or '' end
        if type(vars) ~= 'table' then return str end
        
        return (str:gsub('%%{([^}]+)}', function(key)
            return vars[key] or ''
        end))
    end
    
    -- Global locale table
    _G.Locale = Locale
end

-- Export for other resources
if IsDuplicityVersion() then
    exports('GetLocale', function() return Locale end)
end

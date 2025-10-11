local capturing = false
local overlay = false
local autoRecord = true
local seqIndex = 1
local sequences = {}

-- Basic cinematic bands overlay
local function drawOverlay()
    if not overlay then return end
    -- black bars top/bottom
    DrawRect(0.5, 0.09, 1.0, 0.18, 0, 0, 0, 200)
    DrawRect(0.5, 0.91, 1.0, 0.18, 0, 0, 0, 200)
end

-- Register few curated camera paths across city and feature hotspots
local function buildSequences()
    sequences = {
        {
            label = 'Centro da Cidade',
            start = vector3(-75.0, -818.0, 45.0),
            lookAt = vector3(-50.0, -900.0, 35.0),
            to = vector3(-120.0, -1030.0, 55.0),
            duration = 8000,
        },
        {
            label = 'Hospital & EMS',
            start = vector3(328.0, -575.0, 60.0),
            lookAt = vector3(298.0, -584.0, 43.0),
            to = vector3(350.0, -595.0, 53.0),
            duration = 7000,
        },
        {
            label = 'Polícia & Justiça',
            start = vector3(448.0, -995.0, 60.0),
            lookAt = vector3(438.0, -982.0, 30.0),
            to = vector3(416.0, -1007.0, 45.0),
            duration = 7000,
        },
        {
            label = 'Comércio & Restaurantes',
            start = vector3(-1194.0, -892.0, 30.0),
            lookAt = vector3(-1196.0, -906.0, 13.0),
            to = vector3(-1182.0, -914.0, 20.0),
            duration = 7000,
        },
        {
            label = 'Porto & Logística',
            start = vector3(1045.0, -2915.0, 60.0),
            lookAt = vector3(1200.0, -3000.0, 20.0),
            to = vector3(1300.0, -3230.0, 50.0),
            duration = 8000,
        },
    }
end

local function playSequence(seq)
    local text = seq.text or nil
    local cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamActive(cam, true)
    RenderScriptCams(true, false, 0, true, true)

    local start = seq.start
    local lookAt = seq.lookAt
    local to = seq.to
    local duration = seq.duration or 8000

    SetFocusArea(start.x, start.y, start.z, 0.0, 0.0, 0.0)
    SetCamCoord(cam, start.x, start.y, start.z)
    PointCamAtCoord(cam, lookAt.x, lookAt.y, lookAt.z)

    local startTime = GetGameTimer()
    if autoRecord then
        -- Try Rockstar Editor recording (may be disabled on some builds)
        StartRecording(1)
    end
    while GetGameTimer() - startTime < duration do
        local t = (GetGameTimer() - startTime) / duration
        local nx = start.x + (to.x - start.x) * t
        local ny = start.y + (to.y - start.y) * t
        local nz = start.z + (to.z - start.z) * t
        SetCamCoord(cam, nx, ny, nz)
        PointCamAtCoord(cam, lookAt.x, lookAt.y, lookAt.z)
        if text then
            SetTextFont(0)
            SetTextScale(0.0, 0.5)
            SetTextColour(255, 255, 255, 230)
            SetTextOutline()
            SetTextCentre(true)
            BeginTextCommandDisplayText('STRING')
            AddTextComponentSubstringPlayerName(text)
            EndTextCommandDisplayText(0.5, 0.85)
        end
        drawOverlay()
        Wait(0)
    end

    RenderScriptCams(false, true, 800, true, true)
    DestroyCam(cam, false)
    ClearFocus()
    if autoRecord then
        StopRecordingAndSaveClip()
    end
end

local function startCapture()
    if capturing then return end
    buildSequences()
    capturing = true
    CreateThread(function()
        for i, seq in ipairs(sequences) do
            if not capturing then break end
            BeginTextCommandDisplayHelp('STRING')
            AddTextComponentSubstringPlayerName(('Gravando: %s'):format(seq.label))
            EndTextCommandDisplayHelp(0, false, false, 3000)
            playSequence(seq)
            Wait(800)
        end
        capturing = false
        BeginTextCommandDisplayHelp('STRING')
        AddTextComponentSubstringPlayerName('Captura concluída!')
        EndTextCommandDisplayHelp(0, false, false, 3000)
    end)
end

local function stopCapture()
    capturing = false
    RenderScriptCams(false, true, 500, true, true)
end

RegisterNetEvent('pt-trailer:startClient')
AddEventHandler('pt-trailer:startClient', function(opts)
    overlay = opts and opts.overlay or false
    autoRecord = (GetConvarInt('trailer_autorec', 1) == 1)
    startCapture()
end)

RegisterCommand('trailer_overlay', function()
    overlay = not overlay
    local msg = overlay and 'Overlay ON' or 'Overlay OFF'
    BeginTextCommandDisplayHelp('STRING')
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandDisplayHelp(0, false, false, 2000)
end, false)

RegisterCommand('trailer_stop', function()
    stopCapture()
end, false)

-- Minimal HUD off during capture
CreateThread(function()
    while true do
        if capturing then
            HideHudAndRadarThisFrame()
            drawOverlay()
        end
        Wait(0)
    end
end)

-- Play a single ad-hoc sequence from other resources (scenes director)
RegisterNetEvent('pt-trailer:playSequence')
AddEventHandler('pt-trailer:playSequence', function(seq)
    overlay = seq.overlay or overlay
    autoRecord = (GetConvarInt('trailer_autorec', 1) == 1)
    playSequence(seq)
end)

exports('playSequence', function(seq)
    TriggerEvent('pt-trailer:playSequence', seq)
end)

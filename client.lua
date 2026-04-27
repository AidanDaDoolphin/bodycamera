local bodycamEnabled = false
local previousTexture = nil
local previousDrawable = nil
local lastBeep = 0

local function playBodycamBeep()
    SendNUIMessage({
        action = 'playBeep',
        volume = Config.BeepVolume
    })
end

local function loadAnimDict(dict)
    RequestAnimDict(dict)

    while not HasAnimDictLoaded(dict) do
        Wait(10)
    end
end

local function playToggleAnimation()
    local ped = PlayerPedId()

    local dict = 'clothingtie'
    local anim = 'try_tie_positive_a'

    loadAnimDict(dict)

    TaskPlayAnim(
        ped,
        dict,
        anim,
        8.0,
        -8.0,
        1600,
        49,
        0,
        false,
        false,
        false
    )

    Wait(1600)
    ClearPedTasks(ped)
end

local function cycleBodyArmorTexture()
    local ped = PlayerPedId()
    local component = Config.BodyArmorComponent

    local drawable = GetPedDrawableVariation(ped, component)
    local texture = GetPedTextureVariation(ped, component)

    previousDrawable = drawable
    previousTexture = texture

    local textureCount = GetNumberOfPedTextureVariations(ped, component, drawable)

    if textureCount <= 1 then
        return
    end

    local nextTexture = texture + 1

    if nextTexture >= textureCount then
        nextTexture = 0
    end

    SetPedComponentVariation(
        ped,
        component,
        drawable,
        nextTexture,
        0
    )
end

local function restoreBodyArmorTexture()
    if previousDrawable == nil or previousTexture == nil then
        return
    end

    local ped = PlayerPedId()

    SetPedComponentVariation(
        ped,
        Config.BodyArmorComponent,
        previousDrawable,
        previousTexture,
        0
    )
end

local function drawText(text, x, y, scale)
    SetTextFont(4)
    SetTextScale(scale, scale)
    SetTextColour(255, 255, 255, 255)
    SetTextDropshadow(1, 0, 0, 0, 255)
    SetTextOutline()
    SetTextRightJustify(true)
    SetTextWrap(0.0, x)

    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end

local function drawBodycamOverlay()
    local playerName = GetPlayerName(PlayerId())

    local zuluTime = os.date('!%H:%M:%SZ')
    local zuluDate = os.date('!%Y-%m-%d')

    local x = Config.Overlay.x
    local y = Config.Overlay.y
    local scale = Config.Overlay.scale

    drawText('AXON BODY 4', x, y, scale)
    drawText('REC ●', x, y + 0.025, scale)
    drawText(playerName, x, y + 0.050, scale)
    drawText(zuluDate .. '  ' .. zuluTime, x, y + 0.075, scale)
end

local function toggleBodycam()
    bodycamEnabled = not bodycamEnabled

    CreateThread(function()
        playToggleAnimation()
    end)

    playBodycamBeep()

    if bodycamEnabled then
        cycleBodyArmorTexture()
        lastBeep = GetGameTimer()
    else
        if Config.RestoreTextureOnDisable then
            restoreBodyArmorTexture()
        end
    end
end

RegisterCommand(Config.CommandName, function()
    toggleBodycam()
end, false)

RegisterKeyMapping(
    Config.CommandName,
    'Toggle Bodycam',
    'keyboard',
    Config.DefaultKey
)

CreateThread(function()
    while true do
        if bodycamEnabled then
            Wait(0)
            drawBodycamOverlay()

            local now = GetGameTimer()
            local interval = Config.RecordingBeepInterval * 1000

            if now - lastBeep >= interval then
                playBodycamBeep()
                lastBeep = now
            end
        else
            Wait(500)
        end
    end
end)
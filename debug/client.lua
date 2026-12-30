local devmenu = exports.devmenu
local core = exports.core
local ui = exports.ui
local shop = exports.shop
local isCayoEnabled = false

local function toggleCayoPerico()
    SetIslandHopperEnabled('HeistIsland', isCayoEnabled)
    SetAiGlobalPathNodesType(isCayoEnabled and 1 or 0)

    SetScenarioGroupEnabled('Heist_Island_Peds', isCayoEnabled)
    SetAudioFlag('PlayerOnDLCHeist4Island', isCayoEnabled)

    SetAmbientZoneListStatePersistent('AZL_DLC_Hei4_Island_Zones', isCayoEnabled, isCayoEnabled)
    SetAmbientZoneListStatePersistent('AZL_DLC_Hei4_Island_Disabled_Zones', true, isCayoEnabled)

    SetToggleMinimapHeistIsland(isCayoEnabled)
end

---@param toggle boolean
exports('ToggleCayoPerico', function(toggle)
    isCayoEnabled = toggle
    toggleCayoPerico()
end)

local function spamTestAudio()
    local soundsConfig = core:GetAllSounds()
    if not soundsConfig then
        return
    end

    local soundIds = {
        'gas-moving',
        'headshot',
        'hopouts-intro',
        'lobby-invite',
        'match-found',
    }

    for soundId in pairs(soundsConfig) do
        table.insert(soundIds, soundId)
    end

    for i = 1, 100 do
        ui:playAudio(soundIds[math.random(1, #soundIds)], 0.5, i % 25 == 0)
        Wait(100)
    end
end

local function spamTestHeadshotAudio()
    for i = 1, 15 do
        ui:playAudio('headshot', 0.5, false)
        if math.random() > 0.5 then
            Wait(math.random(25, 250))
        end
    end
end

local function mainMenu()
    if WarMenu.CheckBox('Enable Cayo Perico', isCayoEnabled) then
        isCayoEnabled = not isCayoEnabled
        toggleCayoPerico()
    end

    if WarMenu.Button('Teleport To Cayo') then
        core:TeleportToCoords(vector3(5325.03125, -4882.3452148438, 15.246604919434))
    end

    if WarMenu.CheckBox('Use Dev Recoil', IsUsingDevRecoil()) then
        ToggleUsingDevRecoil()
    end

    local hasChanged, inputValue =
        WarMenu.InputButton('Free Aim Recoil Value', '', '', 100, tostring(GetFreeAimRecoilIncreaseValue()))
    if hasChanged then
        local inputValueNum = tonumber(inputValue)
        if inputValueNum and inputValueNum >= 0.0 then
            SetFreeAimRecoilIncreaseValue(inputValueNum)
        end
    end

    if WarMenu.CheckBox('Use Free Aim Recoil Increase', HasFreeAimRecoilIncrease()) then
        ToggleFreeAimRecoilIncrease()
    end

    if WarMenu.Button('Spam Test Audio') then
        spamTestAudio()
    end

    if WarMenu.Button('Spam Test Headshot Audio') then
        spamTestHeadshotAudio()
    end
end

local function menuDispatch()
    if WarMenu.Begin('misc') then
        mainMenu()
        WarMenu.End()
    end
    return WarMenu.IsAnyMenuOpened()
end

local function registerMenu()
    devmenu:RegisterSubMenu('Misc Tools', menuDispatch, function()
        WarMenu.OpenMenu('misc')
    end)

    WarMenu.CreateMenu('misc', 'Misc Tools', 'Main Menu')
end

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == 'devmenu' then
        registerMenu()
    end
end)

Citizen.CreateThread(function()
    if GetResourceState('devmenu') == 'started' then
        registerMenu()
    end
end)

Citizen.InvokeNative(0x3204a8f8ff77eeca, false) -- SET_ALLOW_STREAM_PROLOGUE_NODES

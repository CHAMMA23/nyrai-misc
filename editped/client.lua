local appearance = exports.appearance
local gamechat = exports.gamechat
local core = exports.core
local ui = exports.ui

local title = 'Edit Appearance'
local station = vec4(-6216.63, -5167.35, 934.04, 202.5) -- TMF lobby, under the CHANGE APPEARANCE sign

local savedCoords = nil
local isEditing = false
local savedWeapon = nil
local inRange = false

---@type CPoint?
local nearbyPoint = nil

local keybind = lib.addKeybind({
    name = 'interact',
    description = 'Interact with world objects & entities',
    defaultKey = 'E',
    onPressed = function(self)
        TriggerEvent('core:onInteractPressed', self)
    end,
    onReleased = function(self)
        TriggerEvent('core:onInteractReleased', self)
    end,
})

-- todo: export to get current interact keybind (should probably move to core)

local function closeTextUI()
    TriggerEvent('ui:stationPromptVisibilityChanged', false)
    local isOpen, currentTitle = ui:isTextUIOpen()
    if isOpen and currentTitle == title then
        ui:hideTextUI()
    end
end

local function onNearby()
    if isEditing or not SanctuaryCanInteract() or IsNuiFocused() then
        inRange = false
        closeTextUI()
        return
    end

    if not ui:isTextUIOpen() then
        ui:setTextUI({
            title = title,
            subtitle = ('Press [%s]'):format(keybind.currentKey),
        })
    end

    TriggerEvent('ui:stationPromptVisibilityChanged', true)
    if not inRange then
        inRange = true
    end
end

local function onExit()
    if inRange then
        inRange = false
    end

    closeTextUI()
end

local function hideChatForEditing()
    gamechat:setChatState('hide')
    gamechat:setChatInputDisabled(true)
    ui:setChatInputVisible(false)
end

local function restoreChatAfterEditing()
    gamechat:restoreChatState()
    gamechat:setChatInputDisabled(false)
end

Citizen.CreateThread(function()
    exports.localpeds:CreatePedPoint({
        model = 'cs_orleans',
        coords = station,
        renderDistance = 150,
        onSpawn = function(entity)
            nearbyPoint = lib.points.new({
                coords = GetEntityCoords(entity),
                distance = 1.5,
                nearby = onNearby,
                onExit = onExit,
            })
        end,
        onDespawn = function()
            if nearbyPoint then
                nearbyPoint:remove()
            end
            closeTextUI()
        end,
    })
end)

AddEventHandler('core:onInteractPressed', function()
    if not inRange or isEditing or not SanctuaryCanInteract() or IsNuiFocused() then
        return
    end

    isEditing = true
    savedWeapon = GetSelectedPedWeapon(PlayerPedId())

    DoScreenFadeOut(0)
    while not IsScreenFadedOut() do
        Wait(0)
    end

    local coords, heading = GetEntityCoords(cache.ped), GetEntityHeading(cache.ped)
    savedCoords = vec4(coords.x, coords.y, coords.z, heading)

    if not NetworkIsInTutorialSession() then
        NetworkStartSoloTutorialSession()
    end

    local deadline = GetGameTimer() + 5000
    while not NetworkIsInTutorialSession() and GetGameTimer() < deadline do
        Wait(0)
    end
    if not NetworkIsInTutorialSession() then
        savedCoords, savedWeapon, isEditing = nil, nil, false
        DoScreenFadeIn(250)
        return
    end

    closeTextUI()
    ui:setWatermarkMicVisible(false)
    ui:setVitalsVisible(false)

    core:TeleportToCoords(require('@core.config.client').characterCreationLocation)

    ClearPedTasksImmediately(cache.ped)
    SetCurrentPedWeapon(cache.ped, `WEAPON_UNARMED`, true)

    DoScreenFadeIn(500)

    hideChatForEditing()

    ui:setTime(8)
    ui:setWeather('CLEAR')

    local config = core:getDefaultAppearanceConfig()
    config.allowExit = true
    core:CustomizeAndSaveAppearance(config)
    DoScreenFadeOut(0)
    while not IsScreenFadedOut() do
        Wait(0)
    end

    ui:resetTime()
    ui:resetWeather()

    if NetworkIsInTutorialSession() then
        NetworkEndTutorialSession()
    end

    if savedCoords then
        core:TeleportToCoords(savedCoords)
        savedCoords = nil
    else
        TriggerEvent('core:client:teleportToSpawn')
    end

    restoreChatAfterEditing()

    ui:setWatermarkMicVisible(true)
    ui:setVitalsVisible(true)
    if savedWeapon and HasPedGotWeapon(PlayerPedId(), savedWeapon, false) then
        SetCurrentPedWeapon(PlayerPedId(), savedWeapon, true)
    end
    savedWeapon = nil

    FreezeEntityPosition(PlayerPedId(), false)
    SetPlayerControl(PlayerId(), true, 0)
    isEditing = false
    DoScreenFadeIn(500)
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() or not isEditing then
        return
    end
    closeTextUI()
    if NetworkIsInTutorialSession() then
        NetworkEndTutorialSession()
    end
    if savedCoords then
        SetEntityCoordsNoOffset(
            PlayerPedId(),
            savedCoords.x,
            savedCoords.y,
            savedCoords.z,
            false,
            false,
            false
        )
        SetEntityHeading(PlayerPedId(), savedCoords.w)
    end
    FreezeEntityPosition(PlayerPedId(), false)
    SetPlayerControl(PlayerId(), true, 0)
    restoreChatAfterEditing()
    ui:resetTime()
    ui:resetWeather()
    ui:setWatermarkMicVisible(true)
    ui:setVitalsVisible(true)
    if savedWeapon and HasPedGotWeapon(PlayerPedId(), savedWeapon, false) then
        SetCurrentPedWeapon(PlayerPedId(), savedWeapon, true)
    end
    savedWeapon = nil
    DoScreenFadeIn(250)
end)

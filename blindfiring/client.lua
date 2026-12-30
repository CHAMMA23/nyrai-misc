local isDisabled = false
local loopStarted = false

local function runDisableBlindFireLoop()
    if loopStarted or not isDisabled then
        return
    end

    loopStarted = true

    CreateThread(function()
        while isDisabled do
            if
                cache.weapon
                and IsPedInCover(cache.ped, false)
                and IsPedArmed(cache.ped, 6)
                and not IsPedAimingFromCover(cache.ped)
            then
                DisableControlAction(0, 24, true)
                DisableControlAction(0, 142, true)
                DisableControlAction(0, 257, true)
            end

            Wait(0)
        end

        loopStarted = false
    end)
end

lib.onCache('weapon', function(weapon)
    Wait(5)

    if not weapon then
        return
    end

    runDisableBlindFireLoop()
end)

---@param state boolean
exports('DisableBlindFiring', function(state)
    isDisabled = state

    if state then
        runDisableBlindFireLoop()
    end
end)

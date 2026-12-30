local isCrouchAllowed = false
local isCrouching = false
local animationSet = 'move_ped_crouched'
local inCrouchMovement = false
local lastStandUpTime = 0

local function canCrouch()
    return not cache.vehicle
        and isCrouchAllowed
        and not IsPedGettingIntoAVehicle(cache.ped)
        and GetVehiclePedIsTryingToEnter(cache.ped) == 0
end

local function enableCrouchMovement()
    SetPedCanPlayAmbientAnims(cache.ped, false)

    if inCrouchMovement then
        return
    end

    if GetPedStealthMovement(cache.ped) then
        SetPedStealthMovement(cache.ped, false, 'DEFAULT_ACTION')
        Wait(100)
    end
    if not canCrouch() then
        return
    end

    SetPedMovementClipset(cache.ped, animationSet, 0.1)
    SetPedStrafeClipset(cache.ped, 'move_ped_crouched_strafing')
    inCrouchMovement = true
end

local function disableCrouchMovement()
    if not inCrouchMovement then
        return
    end

    ResetPedStrafeClipset(cache.ped)
    ResetPedMovementClipset(cache.ped, 0.1)
    SetPedMaxMoveBlendRatio(cache.ped, 1.0)
    SetPedCanPlayAmbientAnims(cache.ped, true)

    inCrouchMovement = false
end

local function isTryingToShoot()
    return IsPedShooting(cache.ped) or IsControlPressed(0, 24) -- INPUT_ATTACK
end

local function isTryingToSprint()
    -- Check if INPUT_SPRINT is held, or if trying to shoot bail early.
    if not IsControlPressed(0, 21) or isTryingToShoot() then
        return false
    end
    -- Check if INPUT_MOVE_UP_ONLY, INPUT_MOVE_LEFT_ONLY or INPUT_MOVE_RIGHT_ONLY is held.
    return IsControlPressed(0, 32) or IsControlPressed(0, 34) or IsControlPressed(0, 35)
end

local function shouldStandUp()
    -- Check if the player is aiming or holding INPUT_AIM
    if IsPlayerFreeAiming(cache.playerId) or IsControlPressed(0, 25) then
        return true
    end
    return isTryingToShoot()
end

local function handleCrouching()
    DisableControlAction(0, 36, true)

    enableCrouchMovement()

    while isCrouching and canCrouch() do
        local currentTime = GetGameTimer()

        -- FIX: People spam tapping. An alternative here is to check for the CPED_CONFIG_FLAG_IsAimingGun flag (instead of an arbitrary time).
        -- However, that can last for more than a second after you finish shooting and people won't like being forced into standing for that long.
        -- Instead, keep standing for the duration between shots, as I can't read minds to know if they let go to stop shooting or they're tapping.
        local msecBetweenShots = math.floor(GetWeaponTimeBetweenShots(cache.weapon) * 1000)
        local roundedShotDelay = math.ceil(msecBetweenShots / 100) * 100

        local isRecentStandup = currentTime - lastStandUpTime < roundedShotDelay

        if shouldStandUp() or isRecentStandup then
            disableCrouchMovement()
            if not isRecentStandup then
                lastStandUpTime = currentTime
            end
        else
            enableCrouchMovement()

            DisableControlAction(0, 36, true)
            if IsPedUsingActionMode(cache.ped) then
                SetPedUsingActionMode(cache.ped, false, -1, 'DEFAULT_ACTION')
            end
        end

        Wait(0)
    end

    disableCrouchMovement()

    if isTryingToSprint() then
        -- Delay forced running for ~100 msec so the transition isn't so abrupt...
        -- Still looks pretty bad though, but this is what was requested.
        Citizen.CreateThread(function()
            Wait(100)
            if not isCrouching and canCrouch() and isTryingToSprint() then
                TaskForceMotionState(cache.ped, `MOTIONSTATE_RUN`, false)
            end
        end)
    end

    isCrouching = false
end

lib.addKeybind({
    name = 'crouch',
    description = 'Crouch',
    defaultKey = 'LCONTROL',
    onReleased = function()
        if isCrouching then
            isCrouching = false
        elseif canCrouch() then
            isCrouching = true
            Citizen.CreateThreadNow(handleCrouching)
        end
    end,
})

exports('SetCanCrouch', function(toggle)
    isCrouchAllowed = toggle

    if isCrouchAllowed then
        RequestAnimSet(animationSet)
    else
        RemoveAnimSet(animationSet)
    end
end)

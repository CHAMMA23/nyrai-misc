local CreateThread = CreateThread
local Wait = Wait

local NetworkGetTargetingMode = NetworkGetTargetingMode
local SetPlayerTargetingMode = SetPlayerTargetingMode
local SetPedConfigFlag = SetPedConfigFlag
local GetSelectedPedWeapon = GetSelectedPedWeapon
local GetWeaponDamageType = GetWeaponDamageType
local GetWeapontypeGroup = GetWeapontypeGroup
local SetPlayerLockon = SetPlayerLockon

---@type table<integer, boolean>
local ignoredHashes = {
    [`WEAPON_UNARMED`] = true,
    [`WEAPON_PARACHUTE`] = true,
}

---@param weapon integer
---@return boolean
local function isMeleeOrUnarmed(weapon)
    if weapon == 0 or ignoredHashes[weapon] then
        return true
    end

    if GetWeapontypeGroup(weapon) == `GROUP_MELEE` then
        return true
    end

    return GetWeaponDamageType(weapon) == 2
end

---@param toggle boolean
local function toggleLockon(toggle)
    SetPedConfigFlag(cache.ped, 43, toggle)
    SetPlayerLockon(cache.playerId, not toggle)
end

CreateThread(function()
    while true do
        local targetingMode = NetworkGetTargetingMode()

        if targetingMode ~= 3 then
            SetPlayerTargetingMode(3)
        else
            Wait(1000)
        end

        Wait(200)
    end
end)

CreateThread(function()
    while true do
        local weapon = GetSelectedPedWeapon(cache.ped)
        local allowLockon = isMeleeOrUnarmed(weapon)

        if allowLockon then
            toggleLockon(false)
        else
            toggleLockon(true)
        end

        Wait(2500)
    end
end)

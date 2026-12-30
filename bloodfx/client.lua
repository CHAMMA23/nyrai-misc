local config = require 'bloodfx.config'

local ui = exports.ui

---@type table<integer, boolean>
local createdPeds = {}

---@type table<integer, integer>
local damagedPedsHealth = {}

---@type string
local FONT_FILE_NAME = 'MozaicGEO'
---@type number
local FONT_ID = exports.fonts:GetFontId(FONT_FILE_NAME)

local kvpKey = 'nyrai:killEffectIndex'

local isTextVisible = false
local killEffectIndex = GetResourceKvpInt(kvpKey)

local victimArmorCrackEnabled = false

---@type HitMarkerSettings
local hitMarkerSettings = {
    attackHitSoundMode = 'ALL',
    attackHitVolume = 1.0,
    victimHitSoundMode = 'HEAD_ONLY',
    victimHitVolume = 1.0,
    markerDamageType = 'MULTI_COLOR',
}
local HIT_MARKER_KVP_KEY = 'nyrai:hitMarkersSettings'

---@param index integer
---@return boolean success
local function setKillEffect(index)
    if index < 0 or index > #config.particleList then
        return false
    end

    killEffectIndex = index
    SetResourceKvpInt(kvpKey, index)

    return true
end

exports('setKillEffect', setKillEffect)

---@return integer index
local function getKillEffect()
    return killEffectIndex
end

exports('getKillEffect', getKillEffect)

---@return table<integer, { id: string, label: string }>
local function getKillEffectOptions()
    local arr = {
        {
            id = '0',
            label = 'Disabled',
        },
    }

    for index, data in pairs(config.particleList) do
        arr[#arr + 1] = {
            id = tostring(index),
            label = data.name,
        }
    end

    return arr
end

exports('getKillEffectOptions', getKillEffectOptions)

---@param fileName string
---@param fontId number
AddEventHandler('fonts:fileRegistered', function(fileName, fontId)
    if fileName ~= FONT_FILE_NAME then
        return
    end

    FONT_ID = fontId
end)

RegisterNetEvent('bloodfx:enterMap', function()
    for _, pedSpawn in pairs(config.pedSpawns) do
        lib.requestModel(pedSpawn.modelHash)

        local ped = CreatePed(
            0,
            pedSpawn.modelHash,
            pedSpawn.position.x,
            pedSpawn.position.y,
            pedSpawn.position.z,
            pedSpawn.position.w,
            false,
            false
        )
        SetEntityMaxHealth(ped, 100000)
        SetEntityHealth(ped, GetEntityMaxHealth(ped))
        SetBlockingOfNonTemporaryEvents(ped, true)
        FreezeEntityPosition(ped, true)
        SetEntityProofs(ped, false, true, true, true, true, true, true, true)
        SetPedSuffersCriticalHits(ped, false)
        createdPeds[ped] = true

        SetModelAsNoLongerNeeded(pedSpawn.modelHash)
    end
end)

RegisterNetEvent('bloodfx:exitMap', function()
    for ped in pairs(createdPeds) do
        DeleteEntity(ped)
    end
end)

---@param resourceName string
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= cache.resource then
        return
    end

    for ped in pairs(createdPeds) do
        DeleteEntity(ped)
    end
end)

AddEventHandler('entityDamaged', function(victimEntity, culpritEntity)
    if
        culpritEntity ~= cache.ped
        or culpritEntity == victimEntity
        or not IsEntityAPed(victimEntity)
        or IsEntityDead(victimEntity)
    then
        return
    end

    local isTestingPed = createdPeds[victimEntity] ~= nil
    if isTestingPed then
        SetEntityHealth(victimEntity, GetEntityMaxHealth(victimEntity))
    end

    local particleData = config.particleList[killEffectIndex]
    if not particleData then
        return
    end

    local hasBone, boneTag = GetPedLastDamageBone(victimEntity)
    if not hasBone or boneTag ~= 0x796E then -- SKEL_Head
        return
    end

    -- Sometimes entityDamaged can be called even though a small or non-existant health change has occured.
    -- Handle this edge case by only display particles when the peds actual health value changes.
    local victimHealth = GetEntityHealth(victimEntity)
    if not isTestingPed and damagedPedsHealth[victimEntity] == victimHealth then
        return
    end

    damagedPedsHealth[victimEntity] = victimHealth

    lib.requestNamedPtfxAsset(particleData.dictionaryName)
    UseParticleFxAsset(particleData.dictionaryName)
    StartParticleFxNonLoopedOnPedBone(
        particleData.clipName,
        victimEntity,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        boneTag,
        particleData.scale,
        false,
        false,
        false
    )
    RemoveNamedPtfxAsset(particleData.dictionaryName)
end)

local function parseFloat(value)
    local integer = tonumber(value)
    local packedInteger = string.pack('i4', integer or 0)
    return string.unpack('f', packedInteger)
end

---@param rotation vector3
---@return vector3
local function rotationToDirection(rotation)
    local z = math.rad(rotation.z)
    local x = math.rad(rotation.x)
    local num = math.abs(math.cos(x))
    return vector3(-math.sin(z) * num, math.cos(z) * num, math.sin(x))
end

---@type table<integer, table>
local victimDamages = {}

---@param victimId integer
---@param damagerId integer
---@param healthTaken integer
---@param isDamageTaken boolean
local function displayDamageOnEntity(victimId, damagerId, healthTaken, isDamageTaken)
    local victimArmor = GetPedArmour(victimId)
    if victimArmorCrackEnabled and victimArmor > 0 and healthTaken > victimArmor then
        ui:playAudio('armor-crack', 0.6, false)
    end

    -- If the victim still has armor, assume that we dealt armor damage, if not then:
    -- Check if the damage added onto their current health goes above their max health.
    local isArmorDamage = victimArmor > 0
    if not isArmorDamage and isDamageTaken then
        isArmorDamage = (GetEntityHealth(victimId) + healthTaken) > GetEntityMaxHealth(victimId)
    end

    local distanceToPlayer = #(GetEntityCoords(damagerId) - GetEntityCoords(victimId))
    local cameraDirection = rotationToDirection(GetFinalRenderedCamRot(2))

    local drawCoords = GetFinalRenderedCamCoord() + (cameraDirection * distanceToPlayer)

    local damageData = victimDamages[victimId]
    if damageData then
        damageData.healthTaken = math.min(damageData.healthTaken + healthTaken, GetEntityMaxHealth(victimId))
        damageData.isArmorDamage = isArmorDamage
        damageData.lastDamaged = GetGameTimer()
        damageData.position = drawCoords
        return
    end

    damageData = {
        healthTaken = healthTaken,
        isArmorDamage = isArmorDamage,
        lastDamaged = GetGameTimer(),
        position = drawCoords,
    }
    victimDamages[victimId] = damageData

    while GetGameTimer() - damageData.lastDamaged < 250 do
        if hitMarkerSettings.markerDamageType == 'DISABLED' then
            break
        end

        BeginTextCommandDisplayText('STRING')
        AddTextComponentSubstringPlayerName(tostring(math.floor(damageData.healthTaken)))

        SetTextFont(FONT_ID or 5)
        SetTextScale(0.3, 0.3)
        SetTextOutline()

        if damageData.isArmorDamage and hitMarkerSettings.markerDamageType == 'MULTI_COLOR' then
            SetTextColour(0, 0, 180, 255)
        else
            SetTextColour(49, 199, 44, 255)
        end

        SetDrawOrigin(damageData.position.x, damageData.position.y, damageData.position.z, 0)
        EndTextCommandDisplayText(0.0, 0.0)
        ClearDrawOrigin()

        Wait(0)
    end

    victimDamages[victimId] = nil
end

---@param targetPlayerSrc Source
---@param damage number
---@param isHeadShot boolean
RegisterNetEvent('bloodfx:showDamage', function(targetPlayerSrc, damage, isHeadShot)
    local audioData = {
        mode = isHeadShot and 'HEAD_ONLY' or 'BODY_ONLY',
        name = isHeadShot and 'headshot' or 'hitmarker',
        volume = isHeadShot and 0.3 or 0.5,
    }

    if
        hitMarkerSettings.attackHitSoundMode == 'ALL'
        or hitMarkerSettings.attackHitSoundMode == audioData.mode
    then
        exports.ui:playAudio(audioData.name, audioData.volume * hitMarkerSettings.attackHitVolume, false)
    end

    if not isTextVisible then
        return
    end

    local targetPlayerIndex = GetPlayerFromServerId(targetPlayerSrc)
    if targetPlayerIndex == -1 then
        return
    end

    local targetPlayerPed = GetPlayerPed(targetPlayerIndex)
    if targetPlayerPed == 0 then
        return
    end

    local currentHealth = GetEntityHealth(targetPlayerPed) - 100
    if currentHealth > 0 then
        damage = math.min(currentHealth, damage)
    end

    displayDamageOnEntity(targetPlayerPed, cache.ped, damage, false)
end)

---@param isVisible boolean
exports('setDamageTextVisible', function(isVisible)
    isTextVisible = isVisible
end)

---@param isEnabled boolean
exports('setVictimAttackAudioEnabled', function(isEnabled)
    victimArmorCrackEnabled = isEnabled
end)

exports('getHitMarkerSettings', function()
    return hitMarkerSettings
end)

local hitMarkerSettingsJson = GetResourceKvpString(HIT_MARKER_KVP_KEY)
if hitMarkerSettingsJson then
    hitMarkerSettings = json.decode(hitMarkerSettingsJson)
end

local function saveHitMarkerTable()
    SetResourceKvp(HIT_MARKER_KVP_KEY, json.encode(hitMarkerSettings))
end

---@param mode HitMarkerSoundMode
---@return boolean
exports('changeAttackSoundMode', function(mode)
    hitMarkerSettings.attackHitSoundMode = mode
    saveHitMarkerTable()
    return true
end)

---@param volume number
---@return boolean
exports('changeAttackSoundVolume', function(volume)
    hitMarkerSettings.attackHitVolume = volume
    saveHitMarkerTable()
    return true
end)

---@param mode HitMarkerSoundMode
---@return boolean
exports('changeVictimSoundMode', function(mode)
    hitMarkerSettings.victimHitSoundMode = mode
    saveHitMarkerTable()
    return true
end)

---@param volume number
---@return boolean
exports('changeVictimSoundVolume', function(volume)
    hitMarkerSettings.victimHitVolume = volume
    saveHitMarkerTable()
    return true
end)

---@param type HitMarkerDamageType
---@return boolean
exports('changeMarkerDamageType', function(type)
    hitMarkerSettings.markerDamageType = type
    saveHitMarkerTable()
    return true
end)

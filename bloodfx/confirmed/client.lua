local config = require 'bloodfx.config'

-- Hopouts cancels native network damage and applies accepted hits itself.
-- Use that confirmation for the selected headshot effect as well.
RegisterNetEvent('bloodfx:showDamage', function(target, _, headshot)
    if not headshot or LocalPlayer.state.activityOwner ~= 'hopouts' then
        return
    end
    local effect = config.particleList[exports.misc:getKillEffect()]
    local index = GetPlayerFromServerId(target)
    local ped = index ~= -1 and GetPlayerPed(index) or 0
    if not effect or ped == 0 or not DoesEntityExist(ped) then
        return
    end
    lib.requestNamedPtfxAsset(effect.dictionaryName)
    if DoesEntityExist(ped) then
        UseParticleFxAsset(effect.dictionaryName)
        StartParticleFxNonLoopedOnPedBone(
            effect.clipName,
            ped,
            0.0,
            0.0,
            0.0,
            0.0,
            0.0,
            0.0,
            0x796E,
            effect.scale,
            false,
            false,
            false
        )
    end
    RemoveNamedPtfxAsset(effect.dictionaryName)
end)

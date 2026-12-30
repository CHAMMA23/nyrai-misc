local busyUntil = 0
local inFlight = false

local function ready(resource)
    if GetResourceState(resource) == 'started' then
        return true
    end
    exports.ui:notify({ text = resource .. ' is currently unavailable.', type = 'error' })
    return false
end

local function trainingMenu()
    if not ready('aimtraining') then
        return
    end
    local options = {}
    for _, map in ipairs(exports.aimtraining:getMapsForUI()) do
        options[#options + 1] = {
            title = map.label,
            description = 'Enter aim practice',
            icon = 'crosshairs',
            onSelect = function()
                -- Recheck location/state when a menu callback runs, not only when opened.
                if not SanctuaryCanInteract() then
                    return
                end
                local ok, err = exports.aimtraining:enterMode(map.label, true)
                if not ok then
                    exports.ui:notify({ text = err or 'Unable to start training.', type = 'error' })
                end
            end,
        }
    end
    lib.registerContext({ id = 'nyrai_sanctuary_training', title = 'NYRA-I / Training', options = options })
    lib.showContext('nyrai_sanctuary_training')
end

function SanctuaryOpenPortal(gate)
    local now = GetGameTimer()
    if inFlight or now < busyUntil or not SanctuaryCanInteract() then
        return false
    end
    busyUntil = now + Sanctuary.portals.cooldownMs
    inFlight = true
    local ok, err = pcall(function()
        -- Existing resources retain all server membership, queue and activity checks.
        if gate.action == 'mode' and ready('gamemodes') then
            exports.gamemodes:enterMode(gate.mode, { returnToSpawn = true })
        elseif gate.action == 'ranked' and ready('ui') then
            ExecuteCommand('queue')
        elseif gate.action == 'training' then
            trainingMenu()
        end
    end)
    inFlight = false
    if not ok then
        print(('[misc:spawn-hub] Portal %s: %s'):format(gate.id, tostring(err)))
        exports.ui:notify({ text = 'This portal is temporarily unavailable.', type = 'error' })
    end
    return ok
end

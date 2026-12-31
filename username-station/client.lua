local ui = exports.ui
local title = 'Change Username'
local inRange = false
local nearbyPoint

local function closePrompt()
    local open, current = ui:isTextUIOpen()
    if open and current == title then
        ui:hideTextUI()
        TriggerEvent('ui:stationPromptVisibilityChanged', false)
    end
    inRange = false
end

CreateThread(function()
    exports.localpeds:CreatePedPoint({
        model = 'cs_orleans',
        coords = vec4(-6184.77, -5168.55, 934.04, 157.4),
        renderDistance = 150,
        onSpawn = function(entity)
            nearbyPoint = lib.points.new({
                coords = GetEntityCoords(entity),
                distance = 1.5,
                nearby = function()
                    if not SanctuaryCanInteract() or IsNuiFocused() then
                        closePrompt()
                        return
                    end
                    if not ui:isTextUIOpen() then
                        ui:setTextUI({ title = title, subtitle = 'Press [E] · 1,000 coins' })
                    end
                    inRange = true
                    TriggerEvent('ui:stationPromptVisibilityChanged', true)
                end,
                onExit = closePrompt,
            })
        end,
        onDespawn = function()
            if nearbyPoint then
                nearbyPoint:remove()
                nearbyPoint = nil
            end
            closePrompt()
        end,
    })
end)

AddEventHandler('core:onInteractPressed', function()
    if not inRange or not SanctuaryCanInteract() or IsNuiFocused() then
        return
    end
    closePrompt()
    ui:openUsernameStation()
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        closePrompt()
    end
end)

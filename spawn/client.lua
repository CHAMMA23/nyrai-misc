local isActive = false

local function handleThread()
    if isActive then
        return
    end

    isActive = true

    CreateThread(function()
        while isActive do
            SetPedMoveRateOverride(cache.ped, 1.5)
            Wait(0)
        end
    end)
end

AddEventHandler('spawn:onEnter', function()
    handleThread()
end)

AddEventHandler('spawn:onExit', function()
    isActive = false
end)
